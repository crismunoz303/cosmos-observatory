import Foundation
import SwiftUI
import Security

// MARK: - Quality-first cloud intelligence

private enum ORCACloudPreferences {
    static let endpoint = "orca.cloud.endpoint"
    static let model = "orca.cloud.model"
    static let enabled = "orca.cloud.enabled"
    static let keychainService = "com.crismunoz303.ORCA.cloud-credential"
    static let keychainAccount = "primary-provider-key"
}

enum ORCACloudCredentialStore {
    static func save(_ secret: String) throws {
        let data = Data(secret.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: ORCACloudPreferences.keychainService,
            kSecAttrAccount as String: ORCACloudPreferences.keychainAccount
        ]
        let update: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let status = SecItemUpdate(query as CFDictionary, update as CFDictionary)
        if status == errSecItemNotFound {
            var insert = query
            update.forEach { insert[$0.key] = $0.value }
            let addStatus = SecItemAdd(insert as CFDictionary, nil)
            guard addStatus == errSecSuccess else { throw ORCAIntelligenceError.keychain(addStatus) }
        } else if status != errSecSuccess {
            throw ORCAIntelligenceError.keychain(status)
        }
    }

    static func load() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: ORCACloudPreferences.keychainService,
            kSecAttrAccount as String: ORCACloudPreferences.keychainAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    static func delete() throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: ORCACloudPreferences.keychainService,
            kSecAttrAccount as String: ORCACloudPreferences.keychainAccount
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw ORCAIntelligenceError.keychain(status)
        }
    }

    static var hasCredential: Bool { load() != nil }
}

enum ORCAIntelligenceError: LocalizedError {
    case invalidEndpoint
    case missingConfiguration
    case unauthorized
    case provider(String)
    case emptyResponse
    case keychain(OSStatus)

    var errorDescription: String? {
        switch self {
        case .invalidEndpoint: return "The provider endpoint is not a valid HTTPS URL."
        case .missingConfiguration: return "Add a provider endpoint, model ID, and API key, then explicitly enable cloud processing."
        case .unauthorized: return "The provider rejected the API key. Check the key and provider permissions."
        case .provider(let message): return message
        case .emptyResponse: return "The provider returned no assistant text."
        case .keychain(let status): return "iOS Keychain operation failed (status \(status))."
        }
    }
}

struct ORCAChatRequest: Encodable {
    struct Message: Encodable {
        let role: String
        let content: String
    }
    let model: String
    let messages: [Message]
    let temperature: Double
}

private struct ORCAChatResponse: Decodable {
    struct Choice: Decodable {
        struct Message: Decodable { let content: String? }
        let message: Message
    }
    let choices: [Choice]
    struct APIError: Decodable { let message: String? }
    let error: APIError?
}

enum ORCACloudClient {
    static func complete(endpoint: String, model: String, apiKey: String,
                         messages: [ORCAChatRequest.Message]) async throws -> String {
        guard let base = URL(string: endpoint.trimmingCharacters(in: .whitespacesAndNewlines)),
              base.scheme?.lowercased() == "https",
              base.host != nil else { throw ORCAIntelligenceError.invalidEndpoint }
        guard !model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !apiKey.isEmpty else { throw ORCAIntelligenceError.missingConfiguration }

        let url: URL
        if base.path.hasSuffix("/chat/completions") {
            url = base
        } else {
            url = base.appendingPathComponent("chat").appendingPathComponent("completions")
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 120
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(
            ORCAChatRequest(model: model, messages: messages, temperature: 0.4)
        )

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ORCAIntelligenceError.provider("The provider returned an invalid HTTP response.")
        }
        guard (200...299).contains(http.statusCode) else {
            if http.statusCode == 401 || http.statusCode == 403 { throw ORCAIntelligenceError.unauthorized }
            let apiMessage = (try? JSONDecoder().decode(ORCAChatResponse.self, from: data).error?.message)
            throw ORCAIntelligenceError.provider(apiMessage ?? "Provider request failed (HTTP \(http.statusCode)).")
        }
        let decoded = try JSONDecoder().decode(ORCAChatResponse.self, from: data)
        guard let content = decoded.choices.first?.message.content?
            .trimmingCharacters(in: .whitespacesAndNewlines), !content.isEmpty else {
            throw ORCAIntelligenceError.emptyResponse
        }
        return content
    }
}

@MainActor
extension ORCAState {
    func sendToORCA(_ text: String) async {
        let requestMode = mode
        conversation.append(ORCAConversationMessage(text: text, isUser: true))

        if (requestMode == .offline || requestMode == .hybrid) && ORCALocalInference.shared.isLoaded {
            let localHistory = conversation.suffix(10).compactMap { item -> ORCALocalChatMessage? in
                if item.isUser {
                    return ORCALocalChatMessage(role: "user", content: item.text)
                }
                if item.text.hasPrefix("📱 LOCAL • ") {
                    return ORCALocalChatMessage(role: "assistant",
                                                content: String(item.text.dropFirst("📱 LOCAL • ".count)))
                }
                if item.text.hasPrefix("☁ CLOUD • ") {
                    return ORCALocalChatMessage(role: "assistant",
                                                content: String(item.text.dropFirst("☁ CLOUD • ".count)))
                }
                return nil
            }
            do {
                let answer = try await ORCALocalInference.shared.generate(messages: localHistory)
                conversation.append(ORCAConversationMessage(text: "📱 LOCAL • \(answer)", isUser: false))
            } catch {
                conversation.append(ORCAConversationMessage(text: "LOCAL ERROR • \(error.localizedDescription) No cloud fallback was attempted.", isUser: false))
            }
            return
        }

        // Offline and Hybrid never silently fall back to a network provider.
        if requestMode == .offline {
            conversation.append(ORCAConversationMessage(
                text: "OFFLINE • No local model is loaded. This message was not sent to any network provider.",
                isUser: false
            ))
            return
        }
        if requestMode == .hybrid {
            conversation.append(ORCAConversationMessage(
                text: "HYBRID ROUTE • No local model is loaded. No cloud request was made. Select Online mode to use the configured provider; per-turn Hybrid cloud approval is not yet available.",
                isUser: false
            ))
            return
        }

        guard requestMode == .online else {
            conversation.append(ORCAConversationMessage(text: "ROUTING ERROR • No provider was contacted.", isUser: false))
            return
        }

        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: ORCACloudPreferences.enabled),
              let endpoint = defaults.string(forKey: ORCACloudPreferences.endpoint),
              let model = defaults.string(forKey: ORCACloudPreferences.model),
              let key = ORCACloudCredentialStore.load() else {
            conversation.append(ORCAConversationMessage(
                text: "ORCA CORE • Cloud processing is not enabled or configured. No conversation data was transmitted. Open Intelligence to configure a provider and explicitly allow cloud processing.",
                isUser: false
            ))
            return
        }

        let recent = conversation.suffix(24).map {
            ORCAChatRequest.Message(role: $0.isUser ? "user" : "assistant", content: $0.text)
        }
        let system = ORCAChatRequest.Message(
            role: "system",
            content: "You are ORCA, the app-level personal AI assistant. Your identity is ORCA, not the publisher or name of the underlying language model. If asked who you are, say you are ORCA, the user's personal AI assistant. Identify the underlying model only when verified metadata is supplied. Never claim capabilities, tool execution, live web access, or device actions unless the app supplied actual results for this turn. Distinguish retrieved evidence from model knowledge, cite only supplied source titles and URLs, never fabricate citations, state uncertainty, and challenge flawed assumptions constructively. Give useful, direct answers."
        )
        conversation.append(ORCAConversationMessage(
            text: "☁ CLOUD ROUTE • Sending this message and recent conversation context to the configured provider.",
            isUser: false
        ))
        do {
            let answer = try await ORCACloudClient.complete(
                endpoint: endpoint, model: model, apiKey: key, messages: [system] + recent
            )
            conversation.append(ORCAConversationMessage(text: "☁ CLOUD • \(answer)", isUser: false))
        } catch {
            conversation.append(ORCAConversationMessage(
                text: "CLOUD ERROR • \(error.localizedDescription) No successful AI response was received.",
                isUser: false
            ))
        }
    }
}

struct ORCAIntelligenceSettingsView: View {
    @State private var endpoint = UserDefaults.standard.string(forKey: ORCACloudPreferences.endpoint) ?? "https://api.openai.com/v1"
    @State private var model = UserDefaults.standard.string(forKey: ORCACloudPreferences.model) ?? ""
    @State private var apiKey = ""
    @State private var allowCloud = UserDefaults.standard.bool(forKey: ORCACloudPreferences.enabled)
    @State private var status = "Cloud processing is disabled until you explicitly enable it."
    @State private var saving = false

    private var hasSavedKey: Bool { ORCACloudCredentialStore.hasCredential }

    var body: some View {
        NavigationStack {
            Form {
                Section("Premium cloud model") {
                    Text("Choose the strongest model your provider account actually makes available. ORCA does not rank models by parameter count or assume that a model name guarantees access.")
                        .font(.footnote).foregroundStyle(.secondary)
                    TextField("HTTPS API base URL", text: $endpoint)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .keyboardType(.URL)
                    TextField("Exact provider model ID", text: $model)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    SecureField("API key (stored in iOS Keychain)", text: $apiKey)
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    HStack {
                        Label(hasSavedKey ? "Credential saved in Keychain" : "No saved credential",
                              systemImage: hasSavedKey ? "lock.fill" : "lock.open")
                            .font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        if hasSavedKey {
                            Button("Remove key", role: .destructive) {
                                do {
                                    try ORCACloudCredentialStore.delete()
                                    status = "Saved provider credential removed."
                                } catch { status = error.localizedDescription }
                            }
                        }
                    }
                    Button("Save provider settings") {
                        do {
                            guard URL(string: endpoint)?.scheme?.lowercased() == "https" else {
                                throw ORCAIntelligenceError.invalidEndpoint
                            }
                            guard !model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                                throw ORCAIntelligenceError.missingConfiguration
                            }
                            UserDefaults.standard.set(endpoint, forKey: ORCACloudPreferences.endpoint)
                            UserDefaults.standard.set(model, forKey: ORCACloudPreferences.model)
                            if !apiKey.isEmpty {
                                try ORCACloudCredentialStore.save(apiKey)
                                apiKey = ""
                            }
                            status = "Settings saved. Cloud use remains controlled by the permission switch below."
                        } catch { status = error.localizedDescription }
                    }
                    .buttonStyle(.borderedProminent)
                }

                Section("Data transmission permission") {
                    Toggle("Allow cloud processing", isOn: $allowCloud)
                        .onChange(of: allowCloud) { _, enabled in
                            UserDefaults.standard.set(enabled, forKey: ORCACloudPreferences.enabled)
                            status = enabled
                                ? "Cloud processing permitted. Messages may be sent to the configured provider when Online mode is active."
                                : "Cloud processing disabled. ORCA will not send conversation messages to the provider."
                        }
                    Text("When enabled in Online mode, conversation context is sent to the provider configured above. Offline mode never uses this route. Hybrid stays on-device when a local model is loaded and will not silently fall back to cloud. Your provider's data handling terms apply.")
                        .font(.footnote).foregroundStyle(.secondary)
                }

                Section("Current quality-first architecture") {
                    Label("Cloud flagship: configurable provider/model", systemImage: "cloud.fill")
                    Label("Local flagship: one active model; runtime/device validation pending", systemImage: "iphone")
                    Label("Specialists: only after measurable task-specific wins", systemImage: "scope")
                    Text("The cloud route is real API inference. Local GGUF import is not yet local inference; ORCA will not claim otherwise.")
                        .font(.footnote).foregroundStyle(.orange)
                }

                Section("Status") { Text(status).font(.footnote) }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Intelligence")
        }
        .preferredColorScheme(.dark)
    }
}
