import Foundation
import Combine

enum ORCAMode: String, CaseIterable, Identifiable {
    case offline = "Offline"
    case online = "Online"
    case hybrid = "Hybrid"
    var id: String { rawValue }
}

enum VerificationStatus: String {
    case verified = "Verified"
    case supported = "Supported"
    case limited = "Limited"
    case unsupported = "Unsupported"
    case unknown = "Unknown"
}

struct CapabilityItem: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
    let status: VerificationStatus
}

struct ORCATask: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    var state: String
}

@MainActor
final class ORCAState: ObservableObject {
    @Published var mode: ORCAMode = .hybrid
    @Published var selectedModel = "No local model loaded"
    @Published var message = ""
    @Published var conversation: [(String, Bool)] = [
        ("ORCA is running. Core services and device capabilities are not yet verified on this iPhone.", false)
    ]
    @Published var tasks: [ORCATask] = [
        ORCATask(title: "First-device verification", detail: "Check device, OS, storage and runtime capabilities.", state: "Not run")
    ]

    func sendMessage() {
        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        conversation.append((text, true))
        conversation.append(("The interface is active, but no inference engine is connected yet. Model execution will remain unavailable until a compatible runtime and model are installed and tested.", false))
        message = ""
    }
}
