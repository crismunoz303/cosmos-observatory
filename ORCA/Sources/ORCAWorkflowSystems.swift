import SwiftUI

private enum ORCAWorkflowStyle {
    static let red = Color(red: 0.82, green: 0.08, blue: 0.16)
    static let muted = Color.white.opacity(0.58)
    static let panel = Color.white.opacity(0.065)
}

// MARK: - Agent configuration registry
// Profiles are real, persistent configuration records. They are deliberately not
// described as executing agents until an inference-backed agent runtime exists.
struct ORCAAgentProfile: Identifiable, Codable {
    let id: String
    let purpose: String
    var enabled: Bool
    var capabilities: Set<String>
    var updatedAt: Date
}

@MainActor
final class ORCAAgentRegistry: ObservableObject {
    @Published private(set) var profiles: [ORCAAgentProfile] = []
    private let url: URL

    init() {
        let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        url = root.appendingPathComponent("ORCA", isDirectory: true).appendingPathComponent("agents-v1.json")
        if let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([ORCAAgentProfile].self, from: data) {
            profiles = decoded
        } else {
            profiles = [
                ORCAAgentProfile(id: "Research", purpose: "Source discovery, evidence review, and synthesis.", enabled: false, capabilities: ["Read selected files"], updatedAt: Date()),
                ORCAAgentProfile(id: "Coding", purpose: "Code analysis, implementation proposals, and patch preparation.", enabled: false, capabilities: ["Read selected files"], updatedAt: Date()),
                ORCAAgentProfile(id: "Security", purpose: "Threat modeling, permission review, and security checks.", enabled: false, capabilities: ["Read selected files"], updatedAt: Date()),
                ORCAAgentProfile(id: "Testing", purpose: "Acceptance tests, regression plans, and result review.", enabled: false, capabilities: ["Read selected files"], updatedAt: Date()),
                ORCAAgentProfile(id: "Systems", purpose: "Architecture, device resources, and subsystem coordination.", enabled: false, capabilities: ["Read selected files"], updatedAt: Date()),
                ORCAAgentProfile(id: "Strategy", purpose: "Planning, prioritization, and competing-hypothesis analysis.", enabled: false, capabilities: ["Read selected files"], updatedAt: Date())
            ]
            save()
        }
    }

    func toggle(_ id: String) {
        guard let index = profiles.firstIndex(where: { $0.id == id }) else { return }
        profiles[index].enabled.toggle()
        profiles[index].updatedAt = Date()
        save()
    }

    func toggleCapability(_ capability: String, for id: String) {
        guard let index = profiles.firstIndex(where: { $0.id == id }) else { return }
        if profiles[index].capabilities.contains(capability) {
            profiles[index].capabilities.remove(capability)
        } else {
            profiles[index].capabilities.insert(capability)
        }
        profiles[index].updatedAt = Date()
        save()
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(profiles).write(to: url, options: .atomic)
            try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: url.path)
        } catch { NSLog("ORCA agent registry save failed: %@", error.localizedDescription) }
    }
}

struct ORCAAgentWorkshopView: View {
    @StateObject private var registry = ORCAAgentRegistry()
    private let scopes = ["Read selected files", "Use local model", "Network research", "Prepare code changes", "Run tests"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    section("ORCA Core", icon: "brain.head.profile") {
                        Text("The Core remains the intended coordinator and decision authority. These profiles now have persistent configuration and individually scoped capability selections.")
                        Text("Configured profiles are not yet executing agents: inference routing, tool execution, and independent agent verification remain separate implementation milestones.")
                            .font(.caption).foregroundStyle(.orange)
                    }
                    ForEach(registry.profiles) { profile in
                        section(profile.id, icon: "person.crop.circle") {
                            Text(profile.purpose).foregroundStyle(.secondary)
                            HStack {
                                Text(profile.enabled ? "Configured" : "Not configured")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(profile.enabled ? Color.green : Color.secondary)
                                Spacer()
                                Button(profile.enabled ? "Disable" : "Configure") { registry.toggle(profile.id) }
                                    .buttonStyle(.borderedProminent).tint(ORCAWorkflowStyle.red)
                            }
                            Text("Capability scopes").font(.subheadline.weight(.semibold))
                            ForEach(scopes, id: \.self) { scope in
                                Button {
                                    registry.toggleCapability(scope, for: profile.id)
                                } label: {
                                    HStack {
                                        Image(systemName: profile.capabilities.contains(scope) ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(profile.capabilities.contains(scope) ? ORCAWorkflowStyle.red : .secondary)
                                        Text(scope).foregroundStyle(.primary)
                                        Spacer()
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                            Text("Saved configuration only. No tool runs or network access are granted by selecting a scope.")
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                }.padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Agent Workshop")
        }
    }

    private func section<Content: View>(_ title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon).font(.headline)
            content().font(.subheadline)
        }
        .padding(15).frame(maxWidth: .infinity, alignment: .leading)
        .background(ORCAWorkflowStyle.panel).clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Persistent task lifecycle
private enum ORCATaskStatus: String, CaseIterable, Codable {
    case queued = "Queued"
    case inProgress = "In progress"
    case awaitingApproval = "Awaiting approval"
    case blocked = "Blocked"
    case completed = "Completed"
}

private struct ORCAWorkItem: Identifiable, Codable {
    let id: UUID
    var title: String
    var detail: String
    var status: ORCATaskStatus
    let createdAt: Date
    var updatedAt: Date
    var result: String?

    init(title: String, detail: String, status: ORCATaskStatus = .queued, result: String? = nil) {
        id = UUID()
        self.title = title
        self.detail = detail
        self.status = status
        createdAt = Date()
        updatedAt = Date()
        self.result = result
    }
}

@MainActor
private final class ORCATaskLedger: ObservableObject {
    @Published var items: [ORCAWorkItem] = []
    private let url: URL

    init() {
        let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        url = root.appendingPathComponent("ORCA", isDirectory: true).appendingPathComponent("task-ledger-v1.json")
        if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode([ORCAWorkItem].self, from: data) {
            items = saved
        } else {
            items = [ORCAWorkItem(title: "First-device capability inspection", detail: "Run the live iOS device, storage, thermal, and app-file probes. This does not verify model inference or USB direct execution.")]
            save()
        }
    }

    func add(title: String, detail: String) {
        let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        items.insert(ORCAWorkItem(title: clean, detail: detail), at: 0)
        save()
    }

    func setStatus(_ item: ORCAWorkItem, _ status: ORCATaskStatus) {
        guard let i = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[i].status = status
        items[i].updatedAt = Date()
        save()
    }

    func completeInspection(_ item: ORCAWorkItem, evidence: String) {
        guard let i = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[i].status = .completed
        items[i].updatedAt = Date()
        items[i].result = evidence
        save()
    }

    func delete(_ item: ORCAWorkItem) {
        items.removeAll { $0.id == item.id }
        save()
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(items).write(to: url, options: .atomic)
            try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: url.path)
        } catch { NSLog("ORCA task ledger save failed: %@", error.localizedDescription) }
    }
}

struct ORCATaskCenterView: View {
    @StateObject private var ledger = ORCATaskLedger()
    @State private var title = ""
    @State private var detail = ""
    @State private var lastInspection: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    section("Create work item", icon: "plus.square") {
                        TextField("Task title", text: $title).textFieldStyle(.roundedBorder)
                        TextField("Description and acceptance criteria", text: $detail, axis: .vertical)
                            .textFieldStyle(.roundedBorder).lineLimit(2...4)
                        Button("Add task") {
                            ledger.add(title: title, detail: detail)
                            title = ""
                            detail = ""
                        }
                        .buttonStyle(.borderedProminent).tint(ORCAWorkflowStyle.red)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    if let lastInspection {
                        section("Latest device inspection", icon: "checkmark.seal") {
                            Text(lastInspection)
                        }
                    }
                    ForEach(ledger.items) { item in
                        section(item.title, icon: "checklist") {
                            Text(item.detail).foregroundStyle(.secondary)
                            HStack {
                                Text(item.status.rawValue.uppercased()).font(.caption.weight(.bold))
                                    .foregroundStyle(item.status == .completed ? .green : ORCAWorkflowStyle.red)
                                Spacer()
                                Text("Updated \(item.updatedAt.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                            if let result = item.result { Text(result).font(.caption).foregroundStyle(.secondary) }
                            if item.title == "First-device capability inspection" && item.status != .completed {
                                Button("Run device inspection") {
                                    let results = ORCACapabilityInspector.inspect()
                                    let verified = results.filter { $0.status == .verified }.count
                                    let evidence = "Executed on this iPhone at \(Date().formatted(date: .abbreviated, time: .shortened)): \(verified) of \(results.count) reported probes returned Verified. Model inference, USB direct inference, vision, and voice remain unverified."
                                    ledger.completeInspection(item, evidence: evidence)
                                    lastInspection = evidence
                                }
                                .buttonStyle(.borderedProminent).tint(ORCAWorkflowStyle.red)
                            }
                            HStack {
                                if item.status == .queued {
                                    Button("Start") { ledger.setStatus(item, .inProgress) }.buttonStyle(.bordered)
                                }
                                if item.status == .inProgress {
                                    Button("Request approval") { ledger.setStatus(item, .awaitingApproval) }.buttonStyle(.bordered)
                                    Button("Mark blocked") { ledger.setStatus(item, .blocked) }.buttonStyle(.bordered)
                                    Button("Complete") { ledger.setStatus(item, .completed) }.buttonStyle(.borderedProminent).tint(.green)
                                }
                                if item.status == .blocked || item.status == .awaitingApproval {
                                    Button("Resume") { ledger.setStatus(item, .inProgress) }.buttonStyle(.bordered)
                                }
                                Spacer()
                                Button(role: .destructive) { ledger.delete(item) } label: {
                                    Image(systemName: "trash")
                                }.buttonStyle(.borderless)
                            }
                        }
                    }
                    section("Execution boundary", icon: "info.circle") {
                        Text("Task creation, lifecycle transitions, and local history are functional. This is not a background scheduler or agent executor; tasks marked complete through manual controls are owner-recorded outcomes, not proof of automated work.")
                    }
                }.padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Task Center")
        }
    }

    private func section<Content: View>(_ title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon).font(.headline)
            content().font(.subheadline)
        }
        .padding(15).frame(maxWidth: .infinity, alignment: .leading)
        .background(ORCAWorkflowStyle.panel).clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
