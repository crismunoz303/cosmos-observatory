import SwiftUI
import Foundation
import UniformTypeIdentifiers

// MARK: - Model library and GGUF inspection

struct ORCAModelAsset: Identifiable, Codable {
    let id: UUID
    let name: String
    let filename: String
    let localPath: String
    let byteCount: Int64
    let ggufVersion: UInt32
    let tensorCount: UInt64
    let metadataCount: UInt64
    let importedAt: Date
    var runtimeStatus: String

    var sizeLabel: String {
        ByteCountFormatter.string(fromByteCount: byteCount, countStyle: .file)
    }

    var fileURL: URL { ORCAModelLibrary.resolvedURL(for: localPath) }

    init(name: String, filename: String, localPath: String, byteCount: Int64,
         ggufVersion: UInt32, tensorCount: UInt64, metadataCount: UInt64) {
        id = UUID()
        self.name = name
        self.filename = filename
        self.localPath = localPath
        self.byteCount = byteCount
        self.ggufVersion = ggufVersion
        self.tensorCount = tensorCount
        self.metadataCount = metadataCount
        importedAt = Date()
        runtimeStatus = "Imported; inference not yet verified"
    }

    init(id: UUID, name: String, filename: String, localPath: String, byteCount: Int64,
         ggufVersion: UInt32, tensorCount: UInt64, metadataCount: UInt64,
         importedAt: Date, runtimeStatus: String) {
        self.id = id
        self.name = name
        self.filename = filename
        self.localPath = localPath
        self.byteCount = byteCount
        self.ggufVersion = ggufVersion
        self.tensorCount = tensorCount
        self.metadataCount = metadataCount
        self.importedAt = importedAt
        self.runtimeStatus = runtimeStatus
    }
}

struct ORCAGGUFHeader {
    let version: UInt32
    let tensorCount: UInt64
    let metadataCount: UInt64

    static func inspect(url: URL) throws -> ORCAGGUFHeader {
        let handle = try FileHandle(forReadingFrom: url)
        defer { try? handle.close() }
        guard let data = try handle.read(upToCount: 24), data.count == 24 else {
            throw NSError(domain: "ORCAGGUF", code: 1, userInfo: [NSLocalizedDescriptionKey: "File is too small to contain a GGUF header."])
        }
        guard String(data: data.prefix(4), encoding: .ascii) == "GGUF" else {
            throw NSError(domain: "ORCAGGUF", code: 2, userInfo: [NSLocalizedDescriptionKey: "The file does not have the GGUF magic header."])
        }
        func u32(_ offset: Int) -> UInt32 {
            data[offset..<(offset + 4)].enumerated().reduce(UInt32(0)) { $0 | (UInt32($1.element) << (UInt32($1.offset) * 8)) }
        }
        func u64(_ offset: Int) -> UInt64 {
            data[offset..<(offset + 8)].enumerated().reduce(UInt64(0)) { $0 | (UInt64($1.element) << (UInt64($1.offset) * 8)) }
        }
        let version = u32(4)
        guard (2...3).contains(version) else {
            throw NSError(domain: "ORCAGGUF", code: 3, userInfo: [NSLocalizedDescriptionKey: "GGUF version \(version) is outside the versions currently accepted by this inspector."])
        }
        return ORCAGGUFHeader(version: version, tensorCount: u64(8), metadataCount: u64(16))
    }
}

@MainActor
final class ORCAModelLibrary: ObservableObject {
    static let shared = ORCAModelLibrary()

    @Published private(set) var models: [ORCAModelAsset] = []
    @Published var lastImportMessage = "Choose a GGUF file to inspect and import."

    private var catalogURL: URL {
        let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return root.appendingPathComponent("ORCA/ModelLibrary/catalog.json")
    }
    private var modelsDirectory: URL { catalogURL.deletingLastPathComponent().appendingPathComponent("Models", isDirectory: true) }

    nonisolated static func resolvedURL(for storedPath: String) -> URL {
        if storedPath.hasPrefix("/") { return URL(fileURLWithPath: storedPath) }
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return support.appendingPathComponent(storedPath)
    }

    private var relativeModelPathPrefix: String { "ORCA/ModelLibrary/Models/" }

    init() { load() }

    @discardableResult
    func importModel(from source: URL) -> Bool {
        importModel(from: source, copySource: true)
    }

    @discardableResult
    func importDownloadedModel(from source: URL) -> Bool {
        importModel(from: source, copySource: false)
    }

    private func importModel(from source: URL, copySource: Bool) -> Bool {
        let accessing = source.startAccessingSecurityScopedResource()
        defer { if accessing { source.stopAccessingSecurityScopedResource() } }
        do {
            let header = try ORCAGGUFHeader.inspect(url: source)
            let values = try source.resourceValues(forKeys: [.fileSizeKey])
            let size = Int64(values.fileSize ?? 0)
            let available = try? modelsDirectory.resourceValues(forKeys: [.volumeAvailableCapacityKey]).volumeAvailableCapacity
            if let available, Int64(available) < size {
                throw NSError(domain: "ORCAModelLibrary", code: 4, userInfo: [NSLocalizedDescriptionKey: "Not enough available storage to import this model."])
            }
            try FileManager.default.createDirectory(at: modelsDirectory, withIntermediateDirectories: true)
            let safeName = source.lastPathComponent
            let destination = modelsDirectory.appendingPathComponent(UUID().uuidString + "-" + safeName)
            if copySource {
                try FileManager.default.copyItem(at: source, to: destination)
            } else {
                try FileManager.default.moveItem(at: source, to: destination)
            }
            try FileManager.default.setAttributes(
                [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                ofItemAtPath: destination.path
            )
            let asset = ORCAModelAsset(
                name: source.deletingPathExtension().lastPathComponent,
                filename: safeName,
                localPath: relativeModelPathPrefix + destination.lastPathComponent,
                byteCount: size,
                ggufVersion: header.version,
                tensorCount: header.tensorCount,
                metadataCount: header.metadataCount
            )
            models.insert(asset, at: 0)
            try save()

            // A successful import becomes the preferred restore target only when
            // no model is already active. Importing never triggers an expensive load.
            if !ORCALocalInference.shared.isLoaded {
                ORCALocalInference.shared.rememberModelForRestoration(at: destination)
                lastImportMessage = "GGUF verified, stored in ORCA's Model Library, and selected for automatic restoration at the next launch. Load it once to begin using it. Runtime compatibility and inference remain unverified."
            } else {
                lastImportMessage = "GGUF verified and stored in ORCA's Model Library. The currently loaded model remains active; the new model was not loaded."
            }
            return true
        } catch {
            lastImportMessage = "Import failed: \(error.localizedDescription)"
            return false
        }
    }

    func remove(_ model: ORCAModelAsset) {
        do {
            try FileManager.default.removeItem(at: model.fileURL)
            models.removeAll { $0.id == model.id }
            try save()
            lastImportMessage = "Model removed from ORCA's private library."
        } catch {
            lastImportMessage = "Could not remove model: \(error.localizedDescription)"
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: catalogURL),
              let decoded = try? JSONDecoder().decode([ORCAModelAsset].self, from: data) else { return }
        var migrated: [ORCAModelAsset] = []
        for var model in decoded {
            // Older builds stored an absolute container URL. Rebase it to the
            // current Application Support container using the managed filename.
            if model.localPath.hasPrefix("/") {
                let candidate = modelsDirectory.appendingPathComponent(URL(fileURLWithPath: model.localPath).lastPathComponent)
                if FileManager.default.fileExists(atPath: candidate.path) {
                    model = ORCAModelAsset(
                        id: model.id, name: model.name, filename: model.filename,
                        localPath: relativeModelPathPrefix + candidate.lastPathComponent,
                        byteCount: model.byteCount, ggufVersion: model.ggufVersion,
                        tensorCount: model.tensorCount, metadataCount: model.metadataCount,
                        importedAt: model.importedAt, runtimeStatus: model.runtimeStatus
                    )
                }
            }
            if FileManager.default.fileExists(atPath: model.fileURL.path) { migrated.append(model) }
        }
        models = migrated
        // Persist any absolute-path migration so future launches use relative paths.
        try? save()
    }

    private func save() throws {
        try FileManager.default.createDirectory(at: catalogURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(models)
        try data.write(to: catalogURL, options: .atomic)
        try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: catalogURL.path)
    }
}

struct ORCAModelCenterView: View {
    @StateObject private var library = ORCAModelLibrary.shared
    @StateObject private var runtime = ORCALocalInference.shared
    @StateObject private var downloader = ORCAModelDownloadManager()
    @State private var runtimeMessage = ""
    @State private var loadingModel = false
    @State private var importing = false
    @State private var pendingRemoval: ORCAModelAsset?
    @State private var showRemovalConfirmation = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Download models inside ORCA", systemImage: "arrow.down.circle.fill").font(.headline)
                        Text("Download directly into ORCA's managed model storage. No Safari download, Files handoff, or second import copy is needed after transfer.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Qwen3-4B • Q4_K_M").font(.headline)
                            Text("GGUF • 4-bit quantization • approximately 2.5 GB")
                                .font(.caption).foregroundStyle(.secondary)
                            Text("Official Qwen Hugging Face repository")
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                        if downloader.isActive || downloader.expectedBytes > 0 || downloader.state != "Ready" {
                            ProgressView(value: downloader.expectedBytes > 0 ? downloader.fractionCompleted : nil)
                                .tint(Color(red: 0.82, green: 0.08, blue: 0.16))
                            HStack {
                                Text(downloader.expectedBytes > 0 ? "\(Int(downloader.fractionCompleted * 100))%" : "Progress")
                                    .font(.caption.weight(.semibold).monospacedDigit())
                                Spacer()
                                Text(downloader.progressLabel).font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                            }
                            HStack {
                                Label(downloader.speedLabel, systemImage: "speedometer")
                                Spacer()
                                Text(downloader.remainingLabel)
                            }
                            .font(.caption2).foregroundStyle(.secondary)
                            Text(downloader.state).font(.caption).foregroundStyle(.secondary)
                            if !downloader.errorMessage.isEmpty {
                                Text(downloader.errorMessage).font(.caption).foregroundStyle(.orange)
                            }
                            HStack {
                                if downloader.isActive {
                                    Button("Pause") { downloader.pause() }.buttonStyle(.bordered)
                                } else if downloader.state.contains("Paused") || downloader.state.contains("interrupted") {
                                    Button("Resume") { downloader.resume() }.buttonStyle(.borderedProminent)
                                        .tint(Color(red: 0.82, green: 0.08, blue: 0.16))
                                } else if downloader.state == "Cancelled" || downloader.state == "Download failed" {
                                    Button("Start download again") {
                                        guard let url = URL(string: "https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf") else { return }
                                        downloader.start(url: url, filename: "Qwen3-4B-Q4_K_M.gguf")
                                    }
                                    .buttonStyle(.borderedProminent).tint(Color(red: 0.82, green: 0.08, blue: 0.16))
                                }
                                if downloader.isActive || downloader.state.contains("Paused") || downloader.state.contains("interrupted") {
                                    Button("Cancel", role: .destructive) { downloader.cancel() }.buttonStyle(.bordered)
                                }
                            }
                        } else {
                            Button {
                                guard let url = URL(string: "https://huggingface.co/Qwen/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf") else { return }
                                downloader.start(url: url, filename: "Qwen3-4B-Q4_K_M.gguf")
                            } label: {
                                Label("Download Qwen3-4B", systemImage: "arrow.down.to.line")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent).tint(Color(red: 0.82, green: 0.08, blue: 0.16))
                            .disabled(downloader.isActive)
                        }
                        Text("Transfer speed depends on the network and model host. ORCA reports actual received bytes; it does not simulate progress.")
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                    .padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 10) {
                        Label("Local Model Library", systemImage: "shippingbox").font(.headline)
                        Text("Import GGUF models using the iOS Files picker. ORCA checks the file signature and header before copying it into app storage.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Button { importing = true } label: {
                            Label("Import GGUF from Files", systemImage: "square.and.arrow.down")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).tint(Color(red: 0.82, green: 0.08, blue: 0.16))
                        Text(library.lastImportMessage).font(.caption).foregroundStyle(.secondary)
                    }
                    .padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Runtime readiness", systemImage: "cpu").font(.headline)
                        Text("llama.cpp runtime is integrated. A model is not considered verified until it loads successfully and completes the prompt-generation test below.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Label(runtime.isLoaded ? "Runtime: Model loaded" : "Runtime: Ready; no model loaded", systemImage: runtime.isLoaded ? "checkmark.circle.fill" : "cpu")
                            .font(.caption.weight(.semibold)).foregroundStyle(runtime.isLoaded ? .green : .secondary)
                    }
                    .padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 10) {
                        Label("Local inference runtime", systemImage: "cpu").font(.headline)
                        Text(runtime.status).font(.caption).foregroundStyle(.secondary)
                        if runtime.isLoaded {
                            Text("Active: \(runtime.loadedModelName ?? "Unknown model")").font(.subheadline)
                            Button("Unload active model", role: .destructive) { Task { await runtime.unloadModel() } }
                        }
                        if !runtimeMessage.isEmpty { Text(runtimeMessage).font(.caption).foregroundStyle(.secondary) }
                    }
                    .padding().background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 16))

                    Text("Imported models (\(library.models.count))").font(.headline)
                    if library.models.isEmpty {
                        ContentUnavailableView("No models imported", systemImage: "cube.transparent", description: Text("Choose a GGUF model file to begin building your local library."))
                    } else {
                        ForEach(library.models) { model in
                            VStack(alignment: .leading, spacing: 7) {
                                HStack {
                                    Text(model.name).font(.headline)
                                    Spacer()
                                    Button(role: .destructive) {
                                        pendingRemoval = model
                                        showRemovalConfirmation = true
                                    } label: { Image(systemName: "trash") }
                                }
                                Text(model.sizeLabel + " • GGUF v\(model.ggufVersion)")
                                    .font(.caption).foregroundStyle(.secondary)
                                Text("\(model.tensorCount) tensors • \(model.metadataCount) metadata entries")
                                    .font(.caption).foregroundStyle(.secondary)
                                Text(model.runtimeStatus).font(.caption.weight(.medium)).foregroundStyle(.orange)
                                Button(loadingModel ? "Loading…" : "Load and test model") {
                                    guard !loadingModel else { return }
                                    loadingModel = true
                                    Task {
                                        do {
                                            try await runtime.loadModel(at: model.fileURL)
                                            let test = try await runtime.generate("Reply with exactly: ORCA local inference verified.", maxTokens: 24)
                                            runtimeMessage = "Prompt test output: \(test)"
                                        } catch { runtimeMessage = error.localizedDescription }
                                        loadingModel = false
                                    }
                                }
                                .buttonStyle(.borderedProminent).tint(Color(red: 0.82, green: 0.08, blue: 0.16))
                                .disabled(loadingModel || runtime.isLoaded)
                                Text("Imported \(model.importedAt.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                            .padding().frame(maxWidth: .infinity, alignment: .leading)
                            .background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    Text("Model files are copied, not moved. The source selected in Files is preserved. Direct inference from USB is not claimed.")
                        .font(.caption).foregroundStyle(.secondary)
                }.padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Model Manager")
            .onAppear {
                downloader.onDownloadComplete = { fileURL in
                    let imported = library.importDownloadedModel(from: fileURL)
                    downloader.markImported(success: imported, message: library.lastImportMessage)
                    if !imported { try? FileManager.default.removeItem(at: fileURL) }
                }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [UTType(filenameExtension: "gguf") ?? .data], allowsMultipleSelection: true) { result in
                switch result {
                case .success(let urls): urls.forEach { library.importModel(from: $0) }
                case .failure(let error): library.lastImportMessage = "File selection failed: \(error.localizedDescription)"
                }
            }
            .confirmationDialog("Remove this model from ORCA?", isPresented: $showRemovalConfirmation, titleVisibility: .visible) {
                Button("Remove Model", role: .destructive) {
                    if let model = pendingRemoval { library.remove(model) }
                }
                Button("Cancel", role: .cancel) { pendingRemoval = nil }
            } message: {
                Text("The imported copy in ORCA storage will be deleted. The original file in Files will remain untouched.")
            }
        }
    }
}

// MARK: - Self-maintenance, change governance, and permission audit

enum ORCAChangeState: String, Codable, CaseIterable {
    case proposed = "Proposed"
    case approved = "Approved for development"
    case testing = "Testing"
    case readyForOwner = "Ready for owner review"
    case rejected = "Rejected"
}

struct ORCAChangeProposal: Identifiable, Codable {
    let id: UUID
    let title: String
    let rationale: String
    let risk: String
    let createdAt: Date
    var state: ORCAChangeState

    init(title: String, rationale: String, risk: String) {
        id = UUID()
        self.title = title
        self.rationale = rationale
        self.risk = risk
        createdAt = Date()
        state = .proposed
    }
}

struct ORCAAuditEvent: Identifiable, Codable {
    let id: UUID
    let action: String
    let detail: String
    let createdAt: Date
    init(action: String, detail: String) {
        id = UUID()
        self.action = action
        self.detail = detail
        createdAt = Date()
    }
}

@MainActor
final class ORCAMaintenanceGovernance: ObservableObject {
    @Published private(set) var proposals: [ORCAChangeProposal] = []
    @Published private(set) var audit: [ORCAAuditEvent] = []
    @Published var draftTitle = ""
    @Published var draftRationale = ""
    @Published var draftRisk = "Low"

    private var fileURL: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ORCA/Maintenance/governance.json")
    }

    init() {
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode(GovernanceSnapshot.self, from: data) {
            proposals = saved.proposals
            audit = saved.audit
        }
    }

    func propose() {
        let title = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        let item = ORCAChangeProposal(title: title, rationale: draftRationale, risk: draftRisk)
        proposals.insert(item, at: 0)
        record("Proposal created", title)
        draftTitle = ""
        draftRationale = ""
        save()
    }

    func approve(_ item: ORCAChangeProposal) {
        update(item, state: .approved)
        record("Owner approval recorded", "Development may begin for: \(item.title). This is not approval to deploy or replace the installed app.")
        save()
    }

    func reject(_ item: ORCAChangeProposal) {
        update(item, state: .rejected)
        record("Proposal rejected", item.title)
        save()
    }

    private func update(_ item: ORCAChangeProposal, state: ORCAChangeState) {
        guard let index = proposals.firstIndex(where: { $0.id == item.id }) else { return }
        proposals[index].state = state
    }

    private func record(_ action: String, _ detail: String) {
        audit.insert(ORCAAuditEvent(action: action, detail: detail), at: 0)
    }

    private func save() {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(GovernanceSnapshot(proposals: proposals, audit: audit)).write(to: fileURL, options: .atomic)
            try FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication], ofItemAtPath: fileURL.path)
        } catch { NSLog("ORCA governance persistence failed: %@", error.localizedDescription) }
    }
}

private struct GovernanceSnapshot: Codable {
    let proposals: [ORCAChangeProposal]
    let audit: [ORCAAuditEvent]
}

struct ORCAOperationsCenterView: View {
    @StateObject private var governance = ORCAMaintenanceGovernance()
    private let permissionNames = [
        ("Model downloads", "Downloading model files"),
        ("Network access", "Connecting to remote services"),
        ("File imports", "Reading user-selected files"),
        ("Code changes", "Preparing source-code modifications"),
        ("Build and release", "Creating a new IPA for owner review"),
        ("External integrations", "Connecting third-party services")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    section("Self-Maintenance & Evolution", icon: "arrow.trianglehead.2.clockwise.rotate.90") {
                        Text("ORCA's long-term goal is to inspect its own health, identify gaps, research improvements, prepare code changes, test regressions, and build versioned releases.")
                        Text("This release adds the proposal and governance foundation. It does not yet autonomously edit or execute its own source code.")
                            .font(.caption).foregroundStyle(.orange)
                    }

                    section("Improvement proposal", icon: "lightbulb") {
                        TextField("What should ORCA improve?", text: $governance.draftTitle)
                            .textFieldStyle(.roundedBorder)
                        TextField("Why is this needed? Acceptance evidence…", text: $governance.draftRationale, axis: .vertical)
                            .textFieldStyle(.roundedBorder).lineLimit(2...4)
                        Picker("Risk", selection: $governance.draftRisk) {
                            ForEach(["Low", "Medium", "High", "Critical"], id: \.self) { Text($0) }
                        }.pickerStyle(.segmented)
                        Button("Record improvement proposal") { governance.propose() }
                            .buttonStyle(.borderedProminent).tint(Color(red: 0.82, green: 0.08, blue: 0.16))
                            .disabled(governance.draftTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }

                    section("Change pipeline", icon: "checkmark.shield") {
                        Text("Proposed → Owner-approved development → Isolated testing → Evidence review → Owner deployment approval → Versioned IPA → User signing and installation.")
                            .font(.subheadline)
                        Text("Development approval and deployment approval are separate. ORCA cannot grant itself permissions, silently replace its executable, or bypass iOS signing.")
                            .font(.caption).foregroundStyle(.secondary)
                        if governance.proposals.isEmpty {
                            Text("No improvement proposals recorded.").foregroundStyle(.secondary)
                        }
                        ForEach(governance.proposals) { item in
                            VStack(alignment: .leading, spacing: 7) {
                                Text(item.title).font(.headline)
                                Text(item.rationale).font(.subheadline).foregroundStyle(.secondary)
                                HStack {
                                    Text(item.state.rawValue).font(.caption.weight(.semibold))
                                    Spacer()
                                    Text(item.risk + " risk").font(.caption).foregroundStyle(.secondary)
                                }
                                if item.state == .proposed {
                                    HStack {
                                        Button("Approve development") { governance.approve(item) }
                                            .buttonStyle(.borderedProminent).tint(.green)
                                        Button("Reject", role: .destructive) { governance.reject(item) }
                                            .buttonStyle(.bordered)
                                    }
                                }
                            }
                            .padding(10).background(Color.white.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }

                    section("Permission boundaries", icon: "lock.shield") {
                        Text("These are governance boundaries, not active iOS permission grants. Each integration and consequential action must later have its own revocable authorization.")
                        ForEach(permissionNames, id: \.0) { name, detail in
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(name).font(.subheadline.weight(.medium))
                                    Text(detail).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("Approval required").font(.caption2.weight(.semibold)).foregroundStyle(.orange)
                            }
                            Divider().overlay(Color.white.opacity(0.08))
                        }
                    }

                    section("Audit history", icon: "list.bullet.rectangle") {
                        if governance.audit.isEmpty {
                            Text("No governance events yet.").foregroundStyle(.secondary)
                        }
                        ForEach(governance.audit) { event in
                            VStack(alignment: .leading, spacing: 3) {
                                Text(event.action).font(.subheadline.weight(.medium))
                                Text(event.detail).font(.caption).foregroundStyle(.secondary)
                                Text(event.createdAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }

                    section("Developer & Diagnostics", icon: "stethoscope") {
                        Text("System Inspector, live capability checks, model laboratory, agent workshop, code workshop, test center, self-repair center, and change history are required ORCA subsystems. This release establishes the governance entry point; these workbenches still need implementation and device validation.")
                    }
                }.padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("ORCA Operations")
        }
    }

    @ViewBuilder
    private func section<Content: View>(_ title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            Label(title, systemImage: icon).font(.headline)
            content().font(.subheadline)
        }
        .padding(15).frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
