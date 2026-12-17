import Foundation
import Darwin
import CoreFoundation
import CryptoKit

var replacementOccurred = false
let fm = FileManager.default
func fail(_ s: String) -> Never { fputs("\(s)\n", stderr); exit(1) }
func readObject(_ url: URL) throws -> [String: Any] {
    let data = try Data(contentsOf: url)
    guard let o = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { throw StoreError("Invalid JSON object: \(url.lastPathComponent)") }; return o
}
// Each replacement is durable before the next step. This is not a transaction
// across the backup and primary: a failed primary write may advance the backup.
func durableReplace(_ data: Data, _ url: URL) throws {
    let dir = url.deletingLastPathComponent()
    var name = Array(dir.appendingPathComponent(".glance-XXXXXX").path.utf8CString)
    let fd = mkstemp(&name)
    guard fd >= 0 else { throw StoreError("Cannot create temporary store: errno \(errno)") }
    let temp = String(cString: name)
    defer { close(fd); unlink(temp) }
    guard fchmod(fd, 0o600) == 0 else { throw StoreError("Cannot protect temporary store: errno \(errno)") }
    try data.withUnsafeBytes { bytes in
        var offset = 0
        while offset < bytes.count {
            let n = Darwin.write(fd, bytes.baseAddress!.advanced(by: offset), bytes.count - offset)
            if n < 0 && errno == EINTR { continue }
            guard n > 0 else { throw StoreError("Cannot write temporary store: errno \(errno)") }
            offset += n
        }
    }
    guard fsync(fd) == 0 else { throw StoreError("Cannot sync temporary store: errno \(errno)") }
    guard rename(temp, url.path) == 0 else { throw StoreError("Cannot replace store: errno \(errno)") }
    replacementOccurred = true
    let dfd = open(dir.path, O_RDONLY)
    guard dfd >= 0 else { throw StoreError("Cannot sync store directory (errno \(errno))") }
    defer { close(dfd) }
    guard fsync(dfd) == 0 else { throw StoreError("Cannot sync store directory (errno \(errno))") }
}
func save(_ object: [String: Any], _ url: URL) throws {
    try validateStore(object)
    let data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
    // Preserve the exact validated predecessor, never an invalid primary.
    if fm.fileExists(atPath: url.path) {
        let prior = try Data(contentsOf: url)
        guard let obj = try JSONSerialization.jsonObject(with: prior) as? [String: Any] else { throw StoreError("Invalid existing store") }
        try validateStore(obj)
        try durableReplace(prior, url.deletingLastPathComponent().appendingPathComponent("store.backup.json"))
    }
    try durableReplace(data, url)
}
func run() throws {
    var args = Array(CommandLine.arguments.dropFirst())
    var root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("ProjectOverview", isDirectory: true)
    if args.first == "--store" {
        guard args.count >= 3 else { throw StoreError("Usage: glance-store [--store DIRECTORY] COMMAND ...") }
        root = URL(fileURLWithPath: args[1], isDirectory: true); args.removeFirst(2)
    }
    args.insert(root.path, at: 0)
    guard args.count >= 2 else { throw StoreError("Usage: glance-store [--store DIRECTORY] list | enroll ID REQUEST SESSION JSON | connect ID SESSION | update ID SESSION VERSION JSON | manage ID VERSION ACTION [ARG] | migrate | recover ...") }
    let command = args[1]
    let storeURL = root.appendingPathComponent("store.json")
    // Atomic replacement means this reads one complete primary snapshot without
    // opening or creating the writer lock. Never fall back to the backup.
    if command == "list" {
        guard args.count == 2 else { throw StoreError("Usage: list") }
        guard fm.fileExists(atPath: storeURL.path) else { throw StoreError("Store does not exist: \(root.path)") }
        var result = try readObject(storeURL)
        try validateStore(result)
        if strictInteger(result["schema"]) == 2, let generation = result["generation"] as? String,
           var projects = result["projects"] as? [String: [String: Any]] {
            for (id, var record) in projects { record["updateToken"] = generation + ":" + String(strictInteger(record["version"])!); projects[id] = record }
            result["projects"] = projects
        }
        print(String(data: try JSONSerialization.data(withJSONObject: result, options: [.sortedKeys]), encoding: .utf8)!)
        return
    }
    if command == "enroll" { try fm.createDirectory(at: root, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700]) }
    else if command != "recover" && !fm.fileExists(atPath: root.appendingPathComponent("store.json").path) { throw StoreError("Store does not exist: \(root.path)") }
    let lockPath = root.appendingPathComponent(".lock").path
    let fd = open(lockPath, O_CREAT | O_RDWR, 0o600); guard fd >= 0 else { throw StoreError("Cannot open store lock at \(lockPath) (errno \(errno)); write access to store directory \(root.path) may require a host permission grant") }; defer { close(fd) }
    guard flock(fd, LOCK_EX) == 0 else { throw StoreError("Cannot lock store") }; defer { flock(fd, LOCK_UN) }
    if command == "recover" {
        guard args.count == 5, args[4] == "accept-data-loss" else { throw StoreError("Usage: recover BACKUP_SHA256 PRIMARY_SHA256_OR_missing accept-data-loss") }
        let backupURL = root.appendingPathComponent("store.backup.json")
        let backupData = try Data(contentsOf: backupURL)
        let digest: (Data) -> String = { SHA256.hash(data: $0).map { String(format: "%02x", $0) }.joined() }
        guard digest(backupData) == args[2], let backup = try JSONSerialization.jsonObject(with: backupData) as? [String: Any] else { throw StoreError("Backup changed or invalid") }
        try validateStore(backup)
        let primaryData = fm.fileExists(atPath: storeURL.path) ? try Data(contentsOf: storeURL) : nil
        guard primaryData.map(digest) ?? "missing" == args[3] else { throw StoreError("Primary changed; inspect again") }
        if let primaryData {
            if let object = try? JSONSerialization.jsonObject(with: primaryData) as? [String: Any], (try? validateStore(object)) != nil { throw StoreError("Primary is valid; recovery refused") }
            let archive = root.appendingPathComponent("store.corrupt." + UUID().uuidString + ".json")
            try durableReplace(primaryData, archive)
            print("preserved corrupt primary: \(archive.path)")
        }
        var restored = backup; restored["schema"] = 2; restored["generation"] = UUID().uuidString
        try validateStore(restored)
        let bytes = try JSONSerialization.data(withJSONObject: restored, options: [.prettyPrinted, .sortedKeys])
        try durableReplace(bytes, storeURL)
        print("recovered backup \(args[2]); generation \(restored["generation"]!); later changes may be lost; list to verify")
        return
    }
    if !fm.fileExists(atPath: storeURL.path) && fm.fileExists(atPath: root.appendingPathComponent("store.backup.json").path) { throw StoreError("Primary store missing; backup exists. Explicit recovery required") }
    var store: [String: Any] = fm.fileExists(atPath: storeURL.path) ? try readObject(storeURL) : ["schema": 1, "projects": [:]]
    try validateStore(store)
    guard let schema = strictInteger(store["schema"]), [1, 2].contains(schema), var projects = store["projects"] as? [String: [String: Any]] else { throw StoreError("Invalid store") }
    if command == "migrate" {
        guard args.count == 2, schema == 1 else { throw StoreError("Migration requires a schema-1 store") }
        store["schema"] = 2; store["generation"] = UUID().uuidString; try save(store, storeURL); print("migrated: generation-aware updates enabled; list for tokens"); return
    }
    guard args.count >= 3, valid(args[2]) else { throw StoreError("Invalid project ID") }
    let id = args[2]
    func commit() throws { store["projects"] = projects; try save(store, storeURL) }
    if command == "enroll" {
        guard args.count == 6, valid(args[3]), valid(args[4]) else { throw StoreError("Usage: enroll ID REQUEST SESSION JSON") }
        guard !(store["retiredIDs"] as? [String] ?? []).contains(id) else { throw StoreError("Deleted ID. Choose a new project ID.") }
        let request = args[3], session = args[4]
        if let existing = projects[id] {
            guard existing["request"] as? String == request else { throw StoreError("Project ID already exists") }
            print("already enrolled: \(id)"); return
        }
        guard !projects.values.contains(where: { $0["request"] as? String == request }) else { throw StoreError("Request ID already belongs to another project") }
        let payload = try readObject(URL(fileURLWithPath: args[5]))
        _ = try text(payload, "goal"); _ = try text(payload, "checkpoint"); _ = try text(payload, "status"); try validateChecklist(payload)
        try validateOptionalInput(payload)
        projects[id] = ["schema": 1, "id": id, "request": request, "version": 1, "sessions": [session], "updatedAt": ISO8601DateFormatter().string(from: Date()), "updatedBySession": session, "status": payload]
        try commit(); print("enrolled: \(id)"); return
    }
    guard var record = projects[id] else { throw StoreError("Project not enrolled") }
    guard [1, 2].contains(strictInteger(record["schema"]) ?? 0), record["id"] as? String == id, let version = strictInteger(record["version"]), var sessions = record["sessions"] as? [String] else { throw StoreError("Invalid project record") }
    let expectedToken = schema == 2 ? (store["generation"] as! String) + ":" + String(version) : String(version)
    func applyChanges(_ changes: [String: Any], session: String?) throws {
        var fields = record["status"] as! [String: Any]
        if let checkpoint = changes["checkpoint"] as? String, checkpoint != fields["checkpoint"] as? String {
            fields.removeValue(forKey: "checkpointClosure")
            if (fields["health"] as? [String: Any])?["state"] as? String == "checkpoint-complete" {
                fields.removeValue(forKey: "health")
            }
        }
        for (key, value) in changes {
            if value is NSNull {
                guard session == nil else { throw StoreError("Use edit to clear an optional field") }
                fields.removeValue(forKey: key)
            } else {
                fields[key] = value
            }
        }
        // A replacement tree can complete or remove the old current task.
        // Only discard an inherited pointer. Explicit invalid IDs still fail.
        if changes["checklist"] != nil, changes["currentMilestoneID"] == nil,
           fields["currentMilestoneID"] != nil, (try? validateChecklist(fields)) == nil {
            fields.removeValue(forKey: "currentMilestoneID")
        }
        try validateOptionalInput(changes.filter { !($0.value is NSNull) })
        try validateFields(fields)
        var history = record["history"] as? [[String: Any]] ?? []
        history.append(record.filter { ["status", "updatedAt", "updatedBySession", "manual", "formerSaver"].contains($0.key) })
        record["history"] = Array(history.suffix(5))
        record["status"] = fields
        if session != nil || changes.keys.contains(where: { $0 != "name" }) {
            record["updatedAt"] = ISO8601DateFormatter().string(from: Date())
            record["updatedBySession"] = session
            record["manual"] = session == nil
            record.removeValue(forKey: "formerSaver")
        }
    }
    let archived = record["archived"] != nil
    guard !archived || command == "manage" else { throw StoreError("Restore the project before continuing") }
    if command == "manage" {
        guard args.count >= 5, args[3] == expectedToken else { throw StoreError("Version conflict. Refresh and review your changes.") }
        let action = args[4]
        guard archived == ["restore", "delete"].contains(action) else { throw StoreError("Action unavailable for this project state") }
        switch action {
        case "pin", "unpin", "archive", "complete", "restore":
            guard args.count == 5 else { throw StoreError("Unexpected arguments") }
            switch action {
            case "pin", "unpin": record["pinned"] = action == "pin"
            case "restore": record.removeValue(forKey: "archived")
            default: record["archived"] = action == "complete" ? "completed" : "archived"
            }
        case "disconnect" where args.count == 6:
            guard let index = sessions.firstIndex(of: args[5]) else { throw StoreError("Unknown session") }
            sessions.remove(at: index)
            record["sessions"] = sessions
        case "delete" where args.count == 6 && args[5] == "confirm-delete":
            // Reserve the identifier so a delayed numeric revision cannot hit a new enrollment.
            store["retiredIDs"] = (store["retiredIDs"] as? [String] ?? []) + [id]
            projects.removeValue(forKey: id)
            try commit()
            print("removed from Glance: \(id). The previous backup may still contain this entry.")
            return
        case "edit" where args.count == 6:
            let changes = try readObject(URL(fileURLWithPath: args[5]))
            guard !changes.isEmpty else { throw StoreError("No changes supplied") }
            try applyChanges(changes, session: nil)
        case "undo" where args.count == 5:
            guard var history = record["history"] as? [[String: Any]], let previous = history.popLast() else { throw StoreError("No earlier checkpoint") }
            for key in ["status", "updatedAt", "updatedBySession", "manual", "formerSaver"] { record[key] = previous[key] }
            record["history"] = history
        default: throw StoreError("Invalid management action or arguments")
        }
        if let saver = record["updatedBySession"] as? String, !sessions.contains(saver) {
            record["formerSaver"] = saver
            record.removeValue(forKey: "updatedBySession")
        }
        // Older writers must refuse managed records instead of ignoring the archive flag.
        record["schema"] = 2
        record["version"] = version + 1
        projects[id] = record
        try commit()
        print("saved: \(id) version \(version + 1)")
        return
    }
    if command == "connect" {
        guard args.count == 4, valid(args[3]) else { throw StoreError("Usage: connect ID SESSION") }
        if !sessions.contains(args[3]) { sessions.append(args[3]); record["sessions"] = sessions; record["version"] = version + 1; projects[id] = record; try commit() }
        print("connected: \(id)"); return
    }
    if command == "update" {
        guard args.count == 6, valid(args[3]) else { throw StoreError("Usage: update ID SESSION VERSION JSON") }
        guard sessions.contains(args[3]) else { throw StoreError("Session is not associated; explicitly connect it before updating") }

        guard args[4] == expectedToken else { throw StoreError("Version conflict: list and reconcile before retrying") }
        let payload = try readObject(URL(fileURLWithPath: args[5]))
        _ = try text(payload, "goal"); _ = try text(payload, "checkpoint"); _ = try text(payload, "status"); try validateChecklist(payload)
        try applyChanges(payload, session: args[3])
        record["version"] = version + 1
        projects[id] = record; try commit(); print("updated: \(id) version \(version + 1)"); return
    }

    throw StoreError("Unknown command")
}
do { try run() } catch {
    let guidance = replacementOccurred ? ". A store file was replaced; inspect primary and backup before retrying because the outcome may be uncertain" : ""
    fail("Error: \(error)\(guidance)")
}
