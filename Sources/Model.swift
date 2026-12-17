import Foundation
import CoreFoundation

// JSON integers only; reject booleans, floating-point encodings and unsafe versions.
func strictInteger(_ raw: Any?, max: Int = 9_007_199_254_740_990) -> Int? {
    guard let n = raw as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID(),
          ["c", "s", "i", "l", "q", "C", "S", "I", "L", "Q"].contains(String(cString: n.objCType)),
          let value = n as? Int, value >= 0, value <= max else { return nil }
    return value
}

struct StoreError: Error, CustomStringConvertible { let description: String; init(_ s: String) { description = s } }

func valid(_ s: String) -> Bool { !s.isEmpty && s.count <= 80 && s.range(of: "^[A-Za-z0-9_-]+$", options: .regularExpression) != nil }

func validateOptionalInput(_ fields: [String: Any]) throws {
    for key in ["name", "next", "sources", "effort", "milestones", "contextURL"] where fields[key] != nil {
        guard fields[key] is String else { throw StoreError("Expected text for \(key)") }
    }
    if fields["name"] != nil { _ = try text(fields, "name") }
    if let raw = fields["contextURL"] as? String {
        guard let url = URL(string: raw), let scheme = url.scheme?.lowercased(),
              ["http","https","file","codex"].contains(scheme),
              !["http","https"].contains(scheme) || url.host?.isEmpty == false else { throw StoreError("Invalid context link") }
    }
}

// Legacy optional text was unrestricted. Only enforce stricter types on new inputs.
func validateFields(_ fields: [String: Any]) throws {
    for key in ["goal", "checkpoint", "status"] { _ = try text(fields, key) }
    try validateChecklist(fields)
}

func validateStore(_ store: [String: Any]) throws {
    guard let schema = strictInteger(store["schema"]), [1, 2].contains(schema), let projects = store["projects"] as? [String: [String: Any]] else { throw StoreError("Invalid store envelope") }
    if schema == 2 { guard let generation = store["generation"] as? String, UUID(uuidString: generation) != nil else { throw StoreError("Invalid store generation") } }
    if let raw = store["retiredIDs"] {
        guard let ids = raw as? [String], ids.allSatisfy(valid), Set(ids).isDisjoint(with: projects.keys) else { throw StoreError("Invalid retired IDs") }
    }
    var requests = Set<String>()
    for (id, record) in projects {
        guard valid(id), record["id"] as? String == id, [1, 2].contains(strictInteger(record["schema"]) ?? 0),
              let request = record["request"] as? String, valid(request), requests.insert(request).inserted,
              let version = strictInteger(record["version"]), version >= 1,
              let sessions = record["sessions"] as? [String], (!sessions.isEmpty || strictInteger(record["schema"]) == 2), Set(sessions).count == sessions.count, sessions.allSatisfy(valid),
              let status = record["status"] as? [String: Any] else { throw StoreError("Invalid project record: \(id)") }
        if let state = record["archived"] {
            guard let value = state as? String, ["completed","archived"].contains(value) else { throw StoreError("Invalid archive state") }
        }
        try validateFields(status)
        if let raw = record["history"] {
            guard let history = raw as? [[String: Any]], history.count <= 5 else { throw StoreError("Invalid history") }
            for entry in history {
                guard let fields = entry["status"] as? [String: Any] else { throw StoreError("Invalid history entry") }
                try validateFields(fields)
            }
        }
        if let updater = record["updatedBySession"] { guard let updater = updater as? String, valid(updater), sessions.contains(updater) else { throw StoreError("Invalid updater session: \(id)") } }
    }
}

func text(_ o: [String: Any], _ key: String) throws -> String {
    guard let value = o[key] as? String, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw StoreError("Missing field: \(key)") }; return value
}
func validateUsage(_ raw: Any, scopes: Set<String>) throws {
    guard let u = raw as? [String: Any], let n = u["estimate"] as? NSNumber, CFGetTypeID(n) != CFBooleanGetTypeID(), n.doubleValue.isFinite, n.doubleValue >= 0, n.doubleValue <= 9_007_199_254_740_991, n.doubleValue.rounded(.towardZero) == n.doubleValue else { throw StoreError("Invalid token estimate") }
    guard try text(u, "source").count <= 2000, try text(u, "coverage").count <= 2000 else { throw StoreError("Usage metadata too long") }
    if let scope = u["scope"] { guard let v = scope as? String, scopes.contains(v) else { throw StoreError("Invalid usage scope") } }
    if let asOf = u["asOf"] { guard let v = asOf as? String, !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw StoreError("Invalid usage date") } }
}
func validateHealth(_ payload: [String: Any]) throws {
    guard let raw = payload["health"] else { return }
    guard let health = raw as? [String: Any], let state = health["state"] as? String,
          ["moving", "waiting-on-you", "blocked", "parked", "needs-scoping", "checkpoint-complete"].contains(state),
          let reason = health["reason"] as? String, !reason.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, reason.count <= 2000 else { throw StoreError("Invalid health: supply a supported state and nonempty reason (up to 2000 characters)") }
}
func validateExtras(_ payload: [String: Any]) throws {
    if let raw = payload["externalWait"] {
        guard let v = raw as? [String: Any] else { throw StoreError("Invalid external wait") }
        for key in ["reason", "source"] { guard let value = v[key] as? String, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, value.count <= 2000 else { throw StoreError("External wait needs reason and source") } }
    }
    if let raw = payload["recurring"] {
        guard let v = raw as? [String: Any] else { throw StoreError("Invalid recurring cycle") }
        for key in ["current", "source"] { guard let value = v[key] as? String, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, value.count <= 2000 else { throw StoreError("Recurring cycle needs current and source") } }
        for key in ["last", "next"] { if let value = v[key] { guard let text = value as? String, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, text.count <= 2000 else { throw StoreError("Invalid recurring cycle field") } } }
    }
    if let raw = payload["effortRange"] {
        guard let v = raw as? [String: Any], let min = strictInteger(v["min"]), let max = strictInteger(v["max"]), min <= max,
              let unit = v["unit"] as? String, ["minutes", "hours", "days"].contains(unit),
              let source = v["source"] as? String, !source.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let coverage = v["coverage"] as? String, !coverage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, source.count <= 2000, coverage.count <= 2000 else { throw StoreError("Invalid effort range") }
    }
    if let raw = payload["checkpointClosure"] {
        guard let value = raw as? [String: Any], let state = value["state"] as? String, ["open", "complete"].contains(state), let condition = value["finishCondition"] as? String, !condition.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, condition.count <= 2000 else { throw StoreError("Invalid checkpoint closure") }
        if state == "complete" { guard let evidence = value["evidence"] as? String, !evidence.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, evidence.count <= 2000 else { throw StoreError("Completed checkpoint needs evidence") } }
        if let evidence = value["evidence"] { guard let evidence = evidence as? String, evidence.count <= 2000 else { throw StoreError("Invalid checkpoint evidence") } }
    }
}
func validateChecklist(_ payload: [String: Any]) throws {
    try validateExtras(payload)
    try validateHealth(payload)
    if let usage = payload["tokenUsage"] { try validateUsage(usage, scopes: ["project", "linked-chat"]) }
    guard let raw = payload["checklist"] else { if payload["currentMilestoneID"] != nil { throw StoreError("Current milestone requires a checklist") }; return }
    guard let items = raw as? [[String: Any]] else { throw StoreError("Invalid checklist: expected an array") }
    var ids = Set<String>(), pending = Set<String>(), count = 0
    func visit(_ nodes: [[String: Any]], _ depth: Int) throws {
        guard depth <= 4 else { throw StoreError("Checklist is too deeply nested") }
        for item in nodes {
            count += 1; guard count <= 200 else { throw StoreError("Checklist has too many items") }
            guard let id = item["id"] as? String, valid(id), ids.insert(id).inserted,
                  let title = item["title"] as? String, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  let done = item["done"] as? NSNumber, CFGetTypeID(done) == CFBooleanGetTypeID() else { throw StoreError("Invalid checklist item") }
            if !done.boolValue { pending.insert(id) }
            if let usage = item["tokenUsage"] { try validateUsage(usage, scopes: ["task"]) }
            if let rawChildren = item["children"] { guard let children = rawChildren as? [[String: Any]] else { throw StoreError("Invalid checklist children") }; if done.boolValue && children.contains(where: { ($0["done"] as? NSNumber)?.boolValue == false }) { throw StoreError("Completed item has pending child") }; if !children.isEmpty { try visit(children, depth + 1) } }
        }
    }
    try visit(items, 1)
    if let current = payload["currentMilestoneID"] { guard let id = current as? String, pending.contains(id) else { throw StoreError("Current milestone must identify a pending item") } }
}

