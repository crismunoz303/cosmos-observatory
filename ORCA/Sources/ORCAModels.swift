import Foundation
import Combine
import UIKit

enum ORCAMode: String, CaseIterable, Identifiable, Codable {
    case offline = "Offline"
    case online = "Online"
    case hybrid = "Hybrid"
    var id: String { rawValue }
}

enum VerificationStatus: String, Codable {
    case verified = "Verified"
    case supported = "Supported"
    case limited = "Limited"
    case unsupported = "Unsupported"
    case unknown = "Unknown"
}

enum ORCAMemoryCategory: String, CaseIterable, Identifiable, Codable {
    case conversational = "Conversational"
    case personal = "Personal"
    case project = "Project"
    case knowledge = "Knowledge Library"
    case operational = "Operational"
    case learned = "Learned"

    var id: String { rawValue }
}

struct ORCAConversationMessage: Identifiable, Codable {
    let id: UUID
    let text: String
    let isUser: Bool
    let createdAt: Date

    init(text: String, isUser: Bool, createdAt: Date = Date()) {
        self.id = UUID()
        self.text = text
        self.isUser = isUser
        self.createdAt = createdAt
    }
}

struct ORCAMemoryRecord: Identifiable, Codable {
    let id: UUID
    let text: String
    let category: ORCAMemoryCategory
    let createdAt: Date
    let provenance: String
    let confidence: String

    init(text: String, category: ORCAMemoryCategory, provenance: String = "Entered by user", confidence: String = "User-provided") {
        self.id = UUID()
        self.text = text
        self.category = category
        self.createdAt = Date()
        self.provenance = provenance
        self.confidence = confidence
    }
}

struct ORCATask: Identifiable, Codable {
    let id: UUID
    let title: String
    let detail: String
    var state: String
    let createdAt: Date

    init(title: String, detail: String, state: String) {
        self.id = UUID()
        self.title = title
        self.detail = detail
        self.state = state
        self.createdAt = Date()
    }
}

struct CapabilityItem: Identifiable, Codable {
    let id: UUID
    let name: String
    let detail: String
    let evidence: String
    let status: VerificationStatus
    let checkedAt: Date

    init(name: String, detail: String, evidence: String, status: VerificationStatus, checkedAt: Date = Date()) {
        self.id = UUID()
        self.name = name
        self.detail = detail
        self.evidence = evidence
        self.status = status
        self.checkedAt = checkedAt
    }
}

private struct ORCAPersistedState: Codable {
    var mode: ORCAMode
    var conversation: [ORCAConversationMessage]
    var tasks: [ORCATask]
    var memories: [ORCAMemoryRecord]
    var capabilities: [CapabilityItem]
}

private enum ORCAStore {
    private static var fileURL: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return support.appendingPathComponent("ORCA", isDirectory: true).appendingPathComponent("state-v1.json")
    }

    static func load() -> ORCAPersistedState? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(ORCAPersistedState.self, from: data)
    }

    static func save(_ state: ORCAPersistedState) {
        do {
            let directory = fileURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(state)
            try data.write(to: fileURL, options: .atomic)
            try FileManager.default.setAttributes(
                [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                ofItemAtPath: fileURL.path
            )
        } catch {
            NSLog("ORCA persistence error: %@", error.localizedDescription)
        }
    }
}

enum ORCACapabilityInspector {
    static func inspect() -> [CapabilityItem] {
        let device = UIDevice.current
        let process = ProcessInfo.processInfo
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let storage = try? documents.resourceValues(forKeys: [.volumeAvailableCapacityKey, .volumeTotalCapacityKey])
        let available = storage?.volumeAvailableCapacity
        let total = storage?.volumeTotalCapacity
        let storageDetail: String
        if let available, let total {
            storageDetail = "Available: \(ByteCountFormatter.string(fromByteCount: Int64(available), countStyle: .file)); total: \(ByteCountFormatter.string(fromByteCount: Int64(total), countStyle: .file))."
        } else {
            storageDetail = "iOS did not provide volume capacity values."
        }

        let storageStatus: VerificationStatus = available == nil ? .unknown : .verified
        let thermal: String
        switch process.thermalState {
        case .nominal: thermal = "Normal"
        case .fair: thermal = "Elevated"
        case .serious: thermal = "Serious"
        case .critical: thermal = "Critical"
        @unknown default: thermal = "Unknown"
        }

        let storageProbeURL = FileManager.default.temporaryDirectory.appendingPathComponent("orca-capability-\(UUID().uuidString)")
        let probe = Data("ORCA-storage-check".utf8)
        let storageWritable: Bool = {
            do {
                try probe.write(to: storageProbeURL, options: .atomic)
                let readBack = try Data(contentsOf: storageProbeURL)
                try? FileManager.default.removeItem(at: storageProbeURL)
                return readBack == probe
            } catch {
                try? FileManager.default.removeItem(at: storageProbeURL)
                return false
            }
        }()

        return [
            CapabilityItem(
                name: "Device and operating system",
                detail: "\(device.model) running iOS \(device.systemVersion).",
                evidence: "Read from UIDevice on this device.",
                status: .verified
            ),
            CapabilityItem(
                name: "Available storage",
                detail: storageDetail,
                evidence: "Read volume capacity values from the app's Documents volume.",
                status: storageStatus
            ),
            CapabilityItem(
                name: "App file access",
                detail: storageWritable ? "The app successfully wrote and read a temporary test file." : "The temporary file write/read test failed.",
                evidence: "A temporary file was written, read back, compared, and removed.",
                status: storageWritable ? .verified : .limited
            ),
            CapabilityItem(
                name: "Thermal state",
                detail: "iOS-reported thermal state: \(thermal).",
                evidence: "Read ProcessInfo.thermalState; this is an operating-system state, not a physical temperature reading.",
                status: .verified
            ),
            CapabilityItem(
                name: "Low Power Mode",
                detail: process.isLowPowerModeEnabled ? "Enabled." : "Disabled.",
                evidence: "Read ProcessInfo.isLowPowerModeEnabled.",
                status: .verified
            ),
            CapabilityItem(
                name: "Local model inference",
                detail: "No inference runtime is connected and no model load/inference test has been performed.",
                evidence: "Source inspection: no llama.cpp or MLX runtime integration is present in this build.",
                status: .unknown
            ),
            CapabilityItem(
                name: "USB direct inference",
                detail: "External file access and direct model execution have not been tested.",
                evidence: "No external-volume model loading test has been performed.",
                status: .unknown
            ),
            CapabilityItem(
                name: "Image input and visual understanding",
                detail: "Not implemented in this build: no chat image picker, Camera/Photos/Files attachment flow, or verified image-capable inference path. OCR/classification alone would not establish general visual understanding.",
                evidence: "Source inspection: current conversation UI accepts text only; no end-to-end image attachment or vision model test exists.",
                status: .unknown
            ),
            CapabilityItem(
                name: "Video input and temporal understanding",
                detail: "Not implemented in this build: no chat video picker/recording flow, multi-frame temporal analysis, timestamped interpretation, or verified video-capable inference path. A poster frame alone is not video understanding.",
                evidence: "Source inspection: no end-to-end video attachment or temporal video analysis test exists. Audio interpretation is also unverified and reported separately.",
                status: .unknown
            ),
            CapabilityItem(
                name: "Voice pipeline",
                detail: "Speech recognition and speech synthesis are not connected in this build.",
                evidence: "No end-to-end voice test has been performed.",
                status: .unknown
            )
        ]
    }
}

@MainActor
final class ORCAState: ObservableObject {
    @Published var mode: ORCAMode { didSet { persist() } }
    @Published var selectedModel = "No local model loaded"
    @Published var message = ""
    @Published var conversation: [ORCAConversationMessage] { didSet { persist() } }
    @Published var tasks: [ORCATask] { didSet { persist() } }
    @Published var memories: [ORCAMemoryRecord] { didSet { persist() } }
    @Published var capabilities: [CapabilityItem] { didSet { persist() } }

    init() {
        let saved = ORCAStore.load()
        self.mode = saved?.mode ?? .offline
        self.conversation = saved?.conversation ?? [
            ORCAConversationMessage(text: "ORCA is running. Core services and device capabilities are not yet fully verified on this iPhone.", isUser: false)
        ]
        self.tasks = saved?.tasks ?? [
            ORCATask(title: "First-device verification", detail: "Inspect device, OS, storage, thermal state and available runtime capabilities.", state: "Not run")
        ]
        self.memories = saved?.memories ?? []
        // Re-inspect live device conditions on every launch; persisted snapshots are history, not current truth.
        self.capabilities = ORCACapabilityInspector.inspect()
    }

    func sendMessage() {
        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        conversation.append(ORCAConversationMessage(text: text, isUser: true))
        conversation.append(ORCAConversationMessage(
            text: "The interface is active, but no inference engine is connected yet. This message is a system limitation notice, not an AI-generated answer.",
            isUser: false
        ))
        message = ""
    }

    func addMemory(_ text: String, category: ORCAMemoryCategory) {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        memories.insert(ORCAMemoryRecord(text: value, category: category), at: 0)
    }

    func deleteMemory(_ memory: ORCAMemoryRecord) {
        memories.removeAll { $0.id == memory.id }
    }

    func refreshCapabilities() {
        capabilities = ORCACapabilityInspector.inspect()
    }

    private func persist() {
        ORCAStore.save(ORCAPersistedState(
            mode: mode,
            conversation: conversation,
            tasks: tasks,
            memories: memories,
            capabilities: capabilities
        ))
    }
}
