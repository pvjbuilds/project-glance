func runNativeChecks() {
    let app = NSApplication.shared; app.setActivationPolicy(.accessory)
    let view = Overview(); let window = NSWindow(contentRect: view.frame, styleMask: [.titled], backing: .buffered, defer: false); window.contentView = view
    let child: [String: Any] = ["id":"child", "title":"Child marker", "done":false]
    let projectA: [String: Any] = ["id":"a", "updatedAt":"2026-11-06T00:00:00Z", "status":["name":"Same", "goal":"Goal", "checkpoint":"Checkpoint A", "status":"Active", "tokenUsage":["estimate":1000,"scope":"linked-chat","source":"Fixture source","coverage":"Fixture coverage"], "currentMilestoneID":"parent", "checklist":[["id":"parent", "title":"Parent", "done":false, "children":[child]]]]]
    let projectB: [String: Any] = ["id":"b", "updatedAt":"2026-11-06T00:00:00Z", "status":["name":"Same", "goal":"Goal", "checkpoint":"Checkpoint B", "status":"Active", "checklist":[["id":"other", "title":"Other", "done":false]]]]
    func descendants(_ v: NSView) -> [NSView] { [v] + v.subviews.flatMap(descendants) }
    func has(_ text: String) -> Bool { descendants(view.body).compactMap { $0 as? NSTextField }.contains { $0.stringValue == text } }
    func disclosure() -> NSButton? { descendants(view.body).compactMap { $0 as? NSButton }.first { $0.identifier?.rawValue == "parent" } }
    func freshNextHasDisclosure(_ next: String) -> Bool {
        let fresh = Overview(); let freshWindow = NSWindow(contentRect: fresh.frame, styleMask: [.titled], backing: .buffered, defer: false); freshWindow.contentView = fresh
        var record = projectA; var status = record["status"] as! [String: Any]; status["next"] = next; record["status"] = status
        fresh.render(projects:["a":record], selected:"a", unavailable:false)
        fresh.layoutSubtreeIfNeeded(); return descendants(fresh.body).compactMap { $0 as? NSButton }.contains { $0.title == "Show full" }
    }
    precondition(!freshNextHasDisclosure("Connect one assistant, then verify a saved update."), "fresh one-line Next incorrectly disclosed")
    precondition(!freshNextHasDisclosure("First line has a sensible amount of content.\nSecond line has a sensible amount of content.\nThird line has a sensible amount of content."), "fresh three-line Next incorrectly disclosed")
    precondition(freshNextHasDisclosure("First line has a sensible amount of content.\nSecond line has a sensible amount of content.\nThird line has a sensible amount of content.\nFourth line."), "fresh four-line Next did not disclose")
    precondition(!freshNextHasDisclosure(Array(repeating: "checkpoint", count: 15).joined(separator: " ")), "three wrapped lines incorrectly disclosed")
    precondition(freshNextHasDisclosure(Array(repeating: "checkpoint", count: 20).joined(separator: " ")), "four wrapped lines not disclosed")
    view.render(projects:["a":projectA,"b":projectB], selected:"a", unavailable:false); view.layoutSubtreeIfNeeded(); window.orderFront(nil); window.display(); RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2))
    precondition(view.picker.numberOfItems == 2 && view.picker.itemArray.map { $0.representedObject as? String } == ["a", "b"])
    precondition(has("Child marker") && has("Parent  ·  Current"), "current branch did not expand or identify current")
    precondition(has("Checkpoint") && has("Next"), "field labels missing")
    // Verify hold and release at the native event boundary.
    guard let power = descendants(view).compactMap({ $0 as? NSButton }).first(where: { $0.identifier?.rawValue == "power" }) else { fatalError("Missing hold-to-quit") }
    var exits = 0
    view.onQuit = { exits += 1 }
    func send(_ type: NSEvent.EventType, _ time: Double, outside: Bool = false) {
        let point = power.convert(NSPoint(x: outside ? -5 : power.bounds.midX, y: power.bounds.midY), to: nil)
        let event = NSEvent.mouseEvent(with: type, location: point, modifierFlags: [], timestamp: time, windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)!
        window.sendEvent(event)
    }
    send(.leftMouseDown, 1); send(.leftMouseUp, 2.19)
    send(.leftMouseDown, 3); send(.leftMouseUp, 5, outside: true)
    send(.leftMouseDown, 6); send(.leftMouseDragged, 7.3, outside: true); send(.leftMouseUp, 8)
    send(.leftMouseDown, 9)
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 1.3))
    precondition(exits == 0)
    send(.leftMouseUp, 10.2)
    send(.leftMouseDown, 11)
    power.keyUp(with: NSEvent.keyEvent(with: .keyUp, location: .zero, modifierFlags: [], timestamp: 13, windowNumber: window.windowNumber, context: nil, characters: " ", charactersIgnoringModifiers: " ", isARepeat: false, keyCode: 49)!)
    send(.leftMouseUp, 14, outside: true)
    precondition(exits == 1)
    guard let toggle = descendants(view).compactMap({ $0 as? NSButton }).first(where: { $0.identifier?.rawValue == "theme" }) else { fatalError("missing Dark mode switch") }
    precondition(toggle.state == .on && view.effectiveAppearance.name == .darkAqua)
    let darkBackground = view.layer!.backgroundColor
    toggle.performClick(nil)
    precondition(toggle.state == .off && view.effectiveAppearance.name == .aqua)
    precondition(view.layer!.backgroundColor != darkBackground && has("Checkpoint A"))
    let reopened = Overview()
    precondition(reopened.effectiveAppearance.name == .aqua, "light preference was lost")
    toggle.performClick(nil)
    precondition(view.layer!.backgroundColor == darkBackground && Overview().effectiveAppearance.name == .darkAqua)
    precondition(has("0 of 1 milestones complete") && !has("Progress"), "milestone count missing or duplicated")
    precondition(!has("Linked chat · ≈1.0K tokens · Project total not measured"), "usage displayed outside Details")
    precondition(view.scroll.scrollerStyle == .overlay && view.scroll.autohidesScrollers, "permanent gutter")
    guard let allProjects = descendants(view).compactMap({ $0 as? NSButton }).first(where: { $0.title == "All projects" }) else { fatalError("all projects action missing") }
    allProjects.performClick(nil); precondition(has("Checkpoint A") && has("Checkpoint B"), "all projects did not show both checkpoints")
    guard let projectButton = descendants(view.body).compactMap({ $0 as? NSButton }).first(where: { $0.identifier?.rawValue == "a" }) else { fatalError("project selection missing") }; projectButton.performClick(nil); precondition(has("Child marker"), "project selection did not open selected project")
    func button(_ title: String) -> NSButton? {
        descendants(view).compactMap { $0 as? NSButton }.first { $0.title == title }
    }
    button("Settings")!.performClick(nil)
    let controls = descendants(view.body).compactMap { $0 as? NSSegmentedControl }
    precondition(controls.count == 2 && button("Reset layout") != nil)
    for control in controls {
        control.selectedSegment = 2
        control.sendAction(control.action, to: control.target)
    }
    let expanded = Overview()
    precondition(expanded.frame.width > 456)
    expanded.render(projects:["a":projectA], selected:"a", unavailable:false)
    precondition(descendants(expanded.body).compactMap { $0 as? NSTextField }.first { $0.stringValue == "Child marker" }!.font!.pointSize > 12)
    button("Reset layout")!.performClick(nil)
    button("Back")!.performClick(nil)
    precondition(has("Checkpoint A"))
    var archivedProject = projectA
    archivedProject["archived"] = "archived"
    view.render(projects:["a":archivedProject,"b":projectB], selected:"a", unavailable:false)
    precondition(has("Checkpoint B") && !has("Checkpoint A"), "archive left stale selection")
    var selectedCommand = ""
    view.onManage = { id, action, _ in selectedCommand = id + ":" + action }
    button("Manage")!.performClick(nil)
    button("Archive")!.performClick(nil)
    precondition(selectedCommand == "b:archive")
    view.render(projects:["a":archivedProject], selected:"a", unavailable:false)
    precondition(view.picker.numberOfItems == 0 && button("Archive (1)") != nil, "last archived project unreachable")
    precondition(button("Edit") == nil && button("Manage") == nil)
    button("Archive (1)")!.performClick(nil)
    precondition(button("Restore") != nil && button("Delete…") != nil)
    button("Active")!.performClick(nil)
    view.render(projects:["a":projectA,"b":projectB], selected:"a", unavailable:false)
    descendants(view.body).compactMap { $0 as? NSButton }.first { $0.identifier?.rawValue == "a" }!.performClick(nil)
    view.render(projects:["a":projectA,"b":projectB], selected:"a", unavailable:false)
    precondition(button("Edit") != nil && button("Manage") != nil)
    view.render(projects:["a":projectA], selected:"a", unavailable:true)
    precondition(button("Edit")?.isEnabled != true && button("Manage")?.isEnabled != true)
    view.render(projects:["a":projectA,"b":projectB], selected:"a", unavailable:false)
    let pasteboard = NSPasteboard(name: NSPasteboard.Name("glance-test-" + UUID().uuidString)); defer { pasteboard.releaseGlobally() }
    let expected = "Add this project to Glance. Read the Glance agent guide at \"\(Bundle.main.bundleURL.appendingPathComponent("Contents/Resources/AgentGuide.md").path)\", use the updater at \"\(Bundle.main.bundleURL.appendingPathComponent("Contents/MacOS/glance-store").path)\", and ask if the project identity is unclear. Add only this project and confirm the saved result."
    precondition(writeSetupPrompt(view.addProjectPrompt(), to: pasteboard) && pasteboard.string(forType: .string) == expected, "actual pasteboard prompt differs")
    var copied = ""; view.onCopyPrompt = { copied = $0; return true }; view.openHelp()
    precondition(has("Using Glance"), "help did not open")
    precondition(view.picker.isHidden && view.headerHelp.title == "Back", "help navigation should hide picker and provide one Back")
    guard let copy = descendants(view).compactMap({ $0 as? NSButton }).first(where: { $0.title == "Copy setup prompt" }) else { fatalError("missing copy") }; copy.performClick(nil)
    precondition(copied.contains("Contents/Resources/AgentGuide.md") && copied.contains("Contents/MacOS/glance-store") && has("Copied. Paste it into your assistant."), "copy prompt or confirmation missing")
    view.onCopyPrompt = { _ in false }; copy.performClick(nil); precondition(has("Could not copy. Try again."), "copy failure missing")
    precondition(view.headerHelp.action == #selector(Overview.closeHelp), "header back unavailable"); view.headerHelp.performClick(nil); precondition(!view.helpMode && view.headerHelp.action == #selector(Overview.openHelp) && has("Child marker"), "header back did not restore overview")

    guard let details = descendants(view).compactMap({ $0 as? NSButton }).first(where: { $0.title == "Details" }) else { fatalError("missing details") }; details.performClick(nil); precondition(has("Fixture coverage") && has("Linked chat · ≈1.0K tokens · Project total not measured"), "details did not expose usage and coverage")

    var healthProject = projectA; var healthStatus = healthProject["status"] as! [String: Any]; healthStatus["health"] = ["state":"waiting-on-you", "reason":"Awaiting a decision"]; healthProject["status"] = healthStatus; healthProject["updatedBySession"] = "codex-example"
    view.render(projects:["a":healthProject], selected:"a", unavailable:false)
    precondition(has("Waiting on you") && has("Awaiting a decision") && has("SAVED AT") && !has("Saved health: Waiting on you · age above is time since save"), "health or saver presentation missing")
    precondition(!has("codex-example") && has("Goal"), "friendly saved time or goal missing")
    guard let technical = descendants(view).compactMap({ $0 as? NSButton }).first(where: { $0.title == "Technical details" }) else { fatalError("technical details missing") }; technical.performClick(nil)
    precondition(has("2026-11-06T00:00:00Z") && has("codex-example"), "technical details did not expose timestamp and session ID")
    var features = projectA; var featureStatus = features["status"] as! [String: Any]
    featureStatus["checkpointClosure"] = ["state":"complete", "finishCondition":"Pass review", "evidence":"Review passed"]
    featureStatus["effortRange"] = ["min":2, "max":4, "unit":"hours", "source":"Prior work", "coverage":"Current checkpoint"]
    featureStatus["recurring"] = ["current":"November", "last":"October complete", "next":"December", "source":"User"]
    featureStatus["externalWait"] = ["reason":"Waiting for reviewer", "source":"Review request"]
    features["status"] = featureStatus
    view.render(projects:["a":features], selected:"a", unavailable:false)
    precondition(has("Pass review") && has("Review passed"), "checkpoint closure details missing")
    precondition(has("2–4 hours") && has("Prior work"), "effort range details missing")
    precondition(has("November") && has("October complete") && has("December"), "recurring cycle details missing")
    precondition(has("Waiting for reviewer") && has("Review request"), "external wait details missing")
    var longNext = projectA; var nextStatus = longNext["status"] as! [String: Any]; let fullNext = Array(repeating: "A detailed next action with its exact spacing.", count: 12).joined(separator: "  "); nextStatus["next"] = fullNext; longNext["status"] = nextStatus
    nextStatus["next"] = "First line\nSecond line\nThird line"; longNext["status"] = nextStatus
    view.render(projects:["a":longNext], selected:"a", unavailable:false); precondition(!descendants(view.body).compactMap({ $0 as? NSButton }).contains(where: { $0.title == "Show full" }), "three lines should not disclose")
    nextStatus["next"] = "First line\nSecond line\nThird line\nFourth line"; longNext["status"] = nextStatus
    view.render(projects:["a":longNext], selected:"a", unavailable:false); precondition(descendants(view.body).compactMap({ $0 as? NSButton }).contains(where: { $0.title == "Show full" }), "four lines should disclose")
    nextStatus["next"] = fullNext; longNext["status"] = nextStatus; view.render(projects:["a":longNext], selected:"a", unavailable:false)
    guard let showFull = descendants(view.body).compactMap({ $0 as? NSButton }).first(where: { $0.title == "Show full" }) else { fatalError("long next action missing disclosure") }; showFull.performClick(nil); precondition(has(fullNext), "full next action changed"); precondition((window.firstResponder as? NSButton)?.title == "Show less", "next disclosure lost focus")
    view.ageLabel?.stringValue = "outdated"; view.render(projects:["a":longNext], selected:"a", unavailable:false); precondition(view.ageLabel?.stringValue != "outdated", "unchanged refresh did not update saved age")
    let priorScroll = view.scroll.contentView.bounds.origin
    var renamedB = projectB; var renamedStatus = renamedB["status"] as! [String: Any]; renamedStatus["name"] = "Renamed"; renamedB["status"] = renamedStatus
    view.render(projects:["a":projectA,"b":renamedB], selected:"a", unavailable:false)
    precondition(view.picker.itemArray.contains { $0.title == "Renamed" } && view.picker.selectedItem?.representedObject as? String == "a" && has("Child marker") && view.scroll.contentView.bounds.origin == priorScroll, "other project rename did not refresh picker safely")
    guard let button = disclosure() else { fatalError("missing disclosure") }; button.performClick(nil); precondition(!has("Child marker"), "collapse failed")
    view.render(projects:["a":projectA,"b":projectB], selected:"a", unavailable:false); precondition(!has("Child marker"), "refresh lost collapse")
    view.render(projects:["a":projectA,"b":projectB], selected:"b", unavailable:false); precondition(view.picker.selectedItem?.representedObject as? String == "b")
    view.render(projects:["a":projectA,"b":projectB], selected:"a", unavailable:false); precondition(!has("Child marker"), "switch lost collapse")
    guard let again = disclosure() else { fatalError("missing disclosure") }; again.performClick(nil); precondition(has("Child marker"), "expand failed")
    var bad = projectA["status"] as! [String: Any]; bad["tokenUsage"] = ["estimate":true, "source":"s", "coverage":"c"]; if case .invalid = checklist(bad) {} else { fatalError("invalid usage accepted") }
    bad.removeValue(forKey:"tokenUsage"); bad.removeValue(forKey:"checklist"); bad.removeValue(forKey:"currentMilestoneID"); if case .missing = checklist(bad) {} else { fatalError("legacy not missing") }
    var long = projectA; var longData = long["status"] as! [String: Any]; longData.removeValue(forKey:"currentMilestoneID"); longData["checklist"] = (1...30).map { ["id":"item\($0)", "title":"Milestone \($0)", "done":false] as [String : Any] }; long["status"] = longData
    view.render(projects:["a":long], selected:"a", unavailable:false); view.layoutSubtreeIfNeeded(); let maxScroll = view.body.frame.height - view.scroll.contentSize.height; precondition(maxScroll > 20); view.scroll.contentView.scroll(to:NSPoint(x:0,y:20)); let offset = view.scroll.contentView.bounds.origin.y
    view.render(projects:["a":long], selected:"a", unavailable:false); precondition(view.scroll.contentView.bounds.origin.y == offset, "unchanged refresh moved scroll")
    var aged = projectA; aged["updatedAt"] = "2000-01-01T00:00:00Z"; view.render(projects:["a":aged], selected:"a", unavailable:true)
    precondition(view.ageLabel!.textColor == rust && view.ageLabel!.stringValue.contains("stale") && view.notice.stringValue.contains("Unavailable"), "stale or unavailable warning missing")
    aged["updatedAt"] = "2999-01-01T00:00:00Z"; view.render(projects:["a":aged], selected:"a", unavailable:false)
    precondition(view.ageLabel!.stringValue.contains("Clock mismatch"), "future date warning missing")
    aged["updatedAt"] = "invalid"; view.render(projects:["a":aged], selected:"a", unavailable:false)
    precondition(has("Checkpoint saved time unknown"), "unknown date warning missing")
    view.showAllProjects(); precondition(view.ageLabel == nil, "all-projects should not show selected age")
    let root = URL(fileURLWithPath: CommandLine.arguments[CommandLine.arguments.firstIndex(of: "--store")! + 1], isDirectory: true); try! FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let initial = AppDelegate(); initial.refresh()
    precondition(!initial.unavailable && initial.overview.picker.isHidden && descendants(initial.overview.body).compactMap({ $0 as? NSButton }).contains(where: { $0.title == "Copy setup prompt" }), "missing store did not offer setup")
    try! Data("{".utf8).write(to: root.appendingPathComponent("store.json")); initial.refresh()
    precondition(initial.unavailable && !descendants(initial.overview.body).compactMap({ $0 as? NSButton }).contains(where: { $0.title == "Copy setup prompt" }), "corrupt store showed empty setup")
    try! FileManager.default.removeItem(at: root.appendingPathComponent("store.json"))
    let validRecord: [String: Any] = ["id":"a", "schema":1, "version":1, "request":"request", "sessions":["session"], "status":projectA["status"]!]
    let backup = try! JSONSerialization.data(withJSONObject: ["schema":1, "projects":["a":validRecord]])
    try! backup.write(to: root.appendingPathComponent("store.backup.json")); let broken = Data("{".utf8); try! broken.write(to: root.appendingPathComponent("store.json"))
    let validationDelegate = AppDelegate()
    for (field, value) in [("schema", true), ("recordSchema", true), ("version", true), ("version", -1), ("version", 1.5), ("version", Int.max)] as [(String, Any)] {
        var record = validRecord; var envelope: [String: Any] = ["schema": 1, "projects": ["a": record]]
        if field == "schema" { envelope["schema"] = value } else { record[field == "recordSchema" ? "schema" : "version"] = value; envelope["projects"] = ["a": record] }
        try! JSONSerialization.data(withJSONObject: envelope).write(to: root.appendingPathComponent("invalid.json"))
        precondition(validationDelegate.readValidated(root.appendingPathComponent("invalid.json")) == nil, "invalid numeric record accepted")
        try! JSONSerialization.data(withJSONObject: envelope).write(to: root.appendingPathComponent("store.backup.json")); let fallback = AppDelegate(); fallback.refresh(); precondition(fallback.unavailable && !fallback.usingBackup && fallback.cached.isEmpty, "invalid backup accepted")
    }
    try! backup.write(to: root.appendingPathComponent("store.backup.json"))
    let removal = AppDelegate(); try! backup.write(to: root.appendingPathComponent("store.json")); removal.refresh(); try! FileManager.default.removeItem(at: root.appendingPathComponent("store.json")); removal.refresh(); precondition(removal.unavailable && removal.hasSnapshot && !removal.cached.isEmpty, "removed store lost snapshot or showed empty setup")
    try! broken.write(to: root.appendingPathComponent("store.json"))
    let delegate = AppDelegate(); delegate.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification)); precondition(delegate.status.length == NSStatusItem.squareLength && delegate.status.button?.image?.isTemplate == true && delegate.status.button?.action == #selector(AppDelegate.toggle) && delegate.status.button?.target === delegate)
    precondition(delegate.usingBackup && delegate.unavailable && delegate.cached["a"] != nil, "valid backup not displayed"); precondition((try! Data(contentsOf: root.appendingPathComponent("store.json"))) == broken, "viewer changed corrupt primary")
    try! backup.write(to: root.appendingPathComponent("store.json")); delegate.wake()
    precondition(!delegate.unavailable && !delegate.usingBackup && delegate.cached["a"] != nil && delegate.watcher != nil, "simulated wake did not reload and attach watcher")
    let writer = ProjectWriter(executable: URL(fileURLWithPath: CommandLine.arguments.last!), root: root)
    var badRecord = validRecord
    badRecord["id"] = "broken"
    badRecord["request"] = "broken-request"
    badRecord["status"] = ["goal":"Missing other fields"]
    try! JSONSerialization.data(withJSONObject: ["schema":1, "projects":["a":validRecord, "broken":badRecord]]).write(to: root.appendingPathComponent("store.json"))
    let partial = AppDelegate()
    partial.refresh()
    precondition(partial.unavailable && !partial.usingBackup && partial.cached.count == 1 && partial.overview.notice.stringValue.contains("broken"), "damaged project hid valid project")
    try! backup.write(to: root.appendingPathComponent("store.json"))
    let editor = ProjectEditor(projectA["status"] as! [String: Any])
    let healthEditor = ProjectEditor(healthStatus)
    guard let clear = descendants(healthEditor.alert.accessoryView!).compactMap({ $0 as? NSButton }).first else { fatalError("no way to clear previous health") }
    clear.performClick(nil)
    precondition(healthEditor.changes()["health"] is NSNull)
    precondition(editor.changes().isEmpty)
    editor.inputs["name"]!.stringValue = "Renamed"
    precondition(editor.changes().count == 1)
    try! writer.save("a", record: validRecord, action: "edit", changes: editor.changes())
    delegate.refresh()
    precondition(delegate.overview.picker.title == "Renamed")
    try! writer.save("a", record: delegate.cached["a"]!, action: "archive")
    delegate.refresh()
    precondition(delegate.overview.picker.numberOfItems == 0)
    try! writer.save("a", record: delegate.cached["a"]!, action: "restore")
    delegate.refresh()
    precondition(delegate.overview.picker.title == "Renamed")
    var corruptStatus = validRecord; var corruptFields = corruptStatus["status"] as! [String: Any]; corruptFields["checkpointClosure"] = ["state":"complete", "finishCondition":"No evidence"]; corruptStatus["status"] = corruptFields
    try! JSONSerialization.data(withJSONObject: ["schema":2, "projects":["a":corruptStatus]]).write(to: root.appendingPathComponent("store.json"))
    func waitFor(_ condition: () -> Bool) -> Bool {
        let deadline = Date(timeIntervalSinceNow: 2)
        while !condition() && Date() < deadline { RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.02)) }
        return condition()
    }
    func monitorsReady() -> Bool { delegate.popover.isShown && delegate.localMouseMonitor != nil && delegate.globalMouseMonitor != nil }
    func assertMonitorsReady(_ context: String) {
        let ready = waitFor(monitorsReady)
        precondition(ready, "\(context): shown=\(delegate.popover.isShown), local=\(delegate.localMouseMonitor != nil), global=\(delegate.globalMouseMonitor != nil)")
    }
    delegate.showPopover(); precondition(delegate.overview.notice.stringValue == "Unavailable · showing last saved view", "invalid record was displayed as available")
    assertMonitorsReady("initial show")
    func mouseDown(_ target: NSWindow, _ point: NSPoint) -> NSEvent {
        NSEvent.mouseEvent(with: .leftMouseDown, location: point, modifierFlags: [], timestamp: 0, windowNumber: target.windowNumber, context: nil, eventNumber: 1, clickCount: 1, pressure: 1)!
    }
    let popoverWindow = delegate.overview.window!
    NSApp.sendEvent(mouseDown(popoverWindow, NSPoint(x: 10, y: 10)))
    precondition(delegate.popover.isShown, "inside click closed popover")
    let statusButton = delegate.status.button!
    delegate.dismissForLocalMouseDown(mouseDown(statusButton.window!, statusButton.convert(NSPoint(x: statusButton.bounds.midX, y: statusButton.bounds.midY), to: nil)))
    precondition(delegate.popover.isShown, "status click closed before toggle")
    delegate.toggle(); precondition(waitFor { !delegate.popover.isShown && delegate.localMouseMonitor == nil && delegate.globalMouseMonitor == nil }, "toggle did not close and clean up")
    delegate.toggle(); assertMonitorsReady("toggle reopen")
    NSApp.sendEvent(mouseDown(window, NSPoint(x: 10, y: 10)))
    precondition(waitFor { !delegate.popover.isShown && delegate.localMouseMonitor == nil && delegate.globalMouseMonitor == nil }, "outside event did not close and clean up")
    delegate.popoverDidShow(Notification(name: NSPopover.didShowNotification))
    precondition(delegate.localMouseMonitor == nil && delegate.globalMouseMonitor == nil, "late show callback installed monitors after close")
    delegate.showPopover(); delegate.popover.performClose(nil)
    RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.5))
    precondition(waitFor { !delegate.popover.isShown && delegate.localMouseMonitor == nil && delegate.globalMouseMonitor == nil }, "rapid close left monitors installed")
    delegate.removeMouseMonitors(); delegate.removeMouseMonitors()
    try! backup.write(to: root.appendingPathComponent("store.json"))
    delegate.refresh()
    try! writer.save("a", record: delegate.cached["a"]!, action: "edit", changes: ["name": "Renamed"])
    delegate.refresh()
    // Exercise actual action callbacks and AppKit modal return paths.
    func answer(_ code: NSApplication.ModalResponse, name: String? = nil) {
        let timer = Timer(timeInterval: 0.25, repeats: false) { _ in
            guard let form = NSApp.modalWindow?.contentView else { fatalError("No confirmation dialog") }
            if let name {
                let fields = descendants(form).compactMap { $0 as? NSTextField }.filter { $0.isEditable }
                precondition(fields.count == 5)
                let field = fields.first { $0.stringValue == "Renamed" }!
                NSApp.modalWindow?.makeFirstResponder(nil)
                field.stringValue = name
            }
            NSApp.stopModal(withCode: code)
        }
        RunLoop.main.add(timer, forMode: .modalPanel)
    }
    func press(_ title: String) {
        guard let action = descendants(delegate.overview.body).compactMap({ $0 as? NSButton }).first(where: { $0.title == title }) else { fatalError("Missing button " + title) }
        action.performClick(nil)
        let deadline = Date(timeIntervalSinceNow: 4)
        while delegate.saving && Date() < deadline { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
        precondition(!delegate.saving)
    }
    delegate.showPopover(); assertMonitorsReady("before editing")
    answer(.alertFirstButtonReturn, name: "Edited")
    press("Edit")
    precondition(delegate.overview.picker.title == "Edited", "Edit failed")
    press("Manage")
    press("Archive")
    press("Archive (1)")
    answer(.alertFirstButtonReturn)
    press("Delete…")
    precondition(delegate.cached.count == 1, "Cancel failed")
    answer(.alertSecondButtonReturn)
    press("Delete…")
    precondition(delegate.cached.isEmpty, "Delete failed")

    delegate.showPopover(); assertMonitorsReady("show before termination"); delegate.applicationWillTerminate(Notification(name: NSApplication.willTerminateNotification))
    precondition(delegate.localMouseMonitor == nil && delegate.globalMouseMonitor == nil, "termination did not clean up")
    delegate.popover.performClose(nil)
    let icon = delegate.status.button!.image!; precondition(icon.size.width > 0 && icon.size.width <= 20); print("Native checks passed: power gesture, theme, layout, edit, archive, cancel, delete, stable identity, current default, collapse, refresh, project switch, expansion, invalid/legacy and icon target/size.")
    window.orderOut(nil); NSStatusBar.system.removeStatusItem(delegate.status); testDefaults.removePersistentDomain(forName: testDomain)
}
