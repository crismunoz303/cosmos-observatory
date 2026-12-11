import SwiftUI

private enum ORCAStyle {
    static let background = Color(red: 0.035, green: 0.035, blue: 0.045)
    static let panel = Color(red: 0.085, green: 0.085, blue: 0.10)
    static let red = Color(red: 0.82, green: 0.08, blue: 0.16)
    static let muted = Color.white.opacity(0.58)
}

struct ORCARootView: View {
    @StateObject private var state = ORCAState()
    @State private var selection = 0
    @State private var memoryDraft = ""
    @State private var memoryCategory: ORCAMemoryCategory = .project
    @State private var pendingSearchQuery = ""
    @State private var showSearchApproval = false
    @FocusState private var messageFieldFocused: Bool

    var body: some View {
        ZStack {
            ORCAStyle.background.ignoresSafeArea()
            TabView(selection: $selection) {
                home.tag(0).tabItem { Label("Home", systemImage: "eye") }
                agents.tag(1).tabItem { Label("Agents", systemImage: "person.3") }
                tasks.tag(2).tabItem { Label("Tasks", systemImage: "checklist") }
                models.tag(3).tabItem { Label("Models", systemImage: "cpu") }
                control.tag(4).tabItem { Label("Control", systemImage: "slider.horizontal.3") }
                ORCAOperationsCenterView().tag(5).tabItem { Label("Evolve", systemImage: "arrow.trianglehead.2.clockwise.rotate.90") }
                ORCAIntelligenceSettingsView().tag(6).tabItem { Label("Intelligence", systemImage: "brain") }
                ORCAWebSearchSettingsView().tag(7).tabItem { Label("Web Search", systemImage: "globe") }
            }
            .tint(ORCAStyle.red)
        }
        .preferredColorScheme(.dark)
        .alert("Approve this web search?", isPresented: $showSearchApproval) {
            Button("Cancel", role: .cancel) { pendingSearchQuery = "" }
            Button("Search") {
                let approvedQuery = pendingSearchQuery
                pendingSearchQuery = ""
                Task { await state.performWebSearch(approvedQuery) }
            }
        } message: {
            Text("Only this exact query will be sent to Tavily. No conversation history, memories, files, or images will be transmitted.")
        }
        .task {
            await ORCALocalInference.shared.restoreLastModelIfAvailable()
        }
    }

    private var home: some View {
        NavigationStack {
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(spacing: 18) {
                        eye
                        VStack(spacing: 5) {
                            Text("ORCA").font(.system(size: 30, weight: .bold, design: .rounded)).tracking(5)
                            Text("PERSONAL INTELLIGENCE SYSTEM").font(.caption2).tracking(2).foregroundStyle(ORCAStyle.muted)
                        }
                        HStack {
                            statusPill("MODE: \(state.mode.rawValue.uppercased())")
                            statusPill("CORE: FOUNDATION")
                        }
                        panel {
                            HStack {
                                Label("Conversation", systemImage: "bubble.left.and.bubble.right").font(.headline)
                                Spacer()
                                Text("SAVED ON DEVICE").font(.caption2).foregroundStyle(ORCAStyle.muted)
                            }
                            ForEach(state.conversation) { item in
                                HStack {
                                    if item.isUser { Spacer(minLength: 36) }
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.text).font(.subheadline)
                                        Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption2).foregroundStyle(ORCAStyle.muted)
                                    }
                                    .padding(12)
                                    .background(item.isUser ? ORCAStyle.red.opacity(0.22) : Color.white.opacity(0.07))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                    if !item.isUser { Spacer(minLength: 24) }
                                }
                                .id(item.id)
                            }
                            HStack {
                                TextField("Message ORCA…", text: $state.message, axis: .vertical)
                                    .textFieldStyle(.plain)
                                    .lineLimit(1...4)
                                    .focused($messageFieldFocused)
                                    .submitLabel(.send)
                                    .onSubmit { submitMessage() }
                                Button(action: submitMessage) {
                                    Image(systemName: "arrow.up.circle.fill").font(.title).foregroundStyle(ORCAStyle.red)
                                }
                                .accessibilityLabel("Send message")
                            }
                            .padding(10)
                            .background(Color.black.opacity(0.35))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        panel {
                            Label("Active local model", systemImage: "cpu").font(.headline)
                            Text(state.selectedModel).foregroundStyle(ORCAStyle.muted).font(.subheadline)
                            Text("No model is loaded. ORCA will not claim local inference until a real runtime test succeeds.")
                                .font(.caption).foregroundStyle(ORCAStyle.muted)
                        }
                    }
                    .padding()
                }
                .background(ORCAStyle.background)
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: state.conversation.count) { _, _ in
                    guard let lastID = state.conversation.last?.id else { return }
                    withAnimation(.easeOut(duration: 0.2)) {
                        scrollProxy.scrollTo(lastID, anchor: .bottom)
                    }
                }
                .toolbar(.hidden, for: .navigationBar)
            }
        }
    }

    private func submitMessage() {
        let text = state.message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        state.message = ""
        messageFieldFocused = false
        if text.lowercased().hasPrefix("/search ") {
            let query = String(text.dropFirst(8)).trimmingCharacters(in: .whitespacesAndNewlines)
            guard !query.isEmpty else { return }
            pendingSearchQuery = query
            showSearchApproval = true
            return
        }
        Task { await state.sendToORCA(text) }
    }

    private var eye: some View {
        ZStack {
            Circle().stroke(ORCAStyle.red.opacity(0.35), lineWidth: 1).frame(width: 150, height: 150)
            Circle().stroke(ORCAStyle.red.opacity(0.7), lineWidth: 1).frame(width: 118, height: 118)
            Image(systemName: "eye").font(.system(size: 66, weight: .ultraLight)).foregroundStyle(ORCAStyle.red)
            Circle().fill(ORCAStyle.red).frame(width: 10, height: 10)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 20)
    }

    private var agents: some View { ORCAAgentWorkshopView() }

    private var tasks: some View { ORCATaskCenterView() }

    private var models: some View { ORCAModelCenterView() }

    private var control: some View {
        page("Control Center", subtitle: "Live device inspection, memory and diagnostics") {
            panel {
                Text("Operating mode").font(.headline)
                Picker("Operating mode", selection: $state.mode) {
                    ForEach(ORCAMode.allCases) { mode in Text(mode.rawValue).tag(mode) }
                }
                .pickerStyle(.segmented)
            }

            panel {
                HStack {
                    Text("Capability Inspector").font(.headline)
                    Spacer()
                    Button("Refresh") { state.refreshCapabilities() }
                        .font(.subheadline.weight(.semibold)).foregroundStyle(ORCAStyle.red)
                }
                Text("Results below are read from this device when the inspector runs. Unknown means the capability has not been tested.")
                    .font(.caption).foregroundStyle(ORCAStyle.muted)
                ForEach(state.capabilities) { item in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(item.name).font(.subheadline.weight(.medium))
                            Spacer()
                            Text(item.status.rawValue.uppercased())
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(statusColor(item.status))
                        }
                        Text(item.detail).font(.caption).foregroundStyle(ORCAStyle.muted)
                        Text("Evidence: \(item.evidence)").font(.caption2).foregroundStyle(ORCAStyle.muted)
                        Text("Checked: \(item.checkedAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.caption2).foregroundStyle(ORCAStyle.muted)
                    }
                    .padding(.vertical, 7)
                    if item.id != state.capabilities.last?.id { Divider().overlay(Color.white.opacity(0.08)) }
                }
            }

            panel {
                Text("Memory Center").font(.headline)
                Text("Six independent memory categories. Entries added here are stored locally on this iPhone; they are not automatically inferred from conversations.")
                    .font(.caption).foregroundStyle(ORCAStyle.muted)
                Picker("Category", selection: $memoryCategory) {
                    ForEach(ORCAMemoryCategory.allCases) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(.menu)
                TextField("Add a memory…", text: $memoryDraft, axis: .vertical)
                    .lineLimit(2...4)
                    .padding(10)
                    .background(Color.black.opacity(0.3))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Button {
                    state.addMemory(memoryDraft, category: memoryCategory)
                    memoryDraft = ""
                } label: {
                    Label("Save memory", systemImage: "plus.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(ORCAStyle.red)
                }
                .disabled(memoryDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                HStack {
                    ForEach(ORCAMemoryCategory.allCases) { category in
                        VStack(spacing: 3) {
                            Text("\(state.memories.filter { $0.category == category }.count)")
                                .font(.headline.monospacedDigit())
                            Text(category.rawValue)
                                .font(.system(size: 9)).foregroundStyle(ORCAStyle.muted).multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                if state.memories.isEmpty {
                    Text("No memory entries yet.").font(.caption).foregroundStyle(ORCAStyle.muted)
                } else {
                    ForEach(state.memories) { memory in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(memory.category.rawValue.uppercased())
                                    .font(.caption2.weight(.semibold)).foregroundStyle(ORCAStyle.red)
                                Spacer()
                                Button(role: .destructive) {
                                    state.deleteMemory(memory)
                                } label: {
                                    Image(systemName: "trash").font(.caption)
                                }
                                .accessibilityLabel("Delete memory")
                            }
                            Text(memory.text).font(.subheadline)
                            Text("\(memory.provenance) • \(memory.createdAt.formatted(date: .abbreviated, time: .shortened))")
                                .font(.caption2).foregroundStyle(ORCAStyle.muted)
                        }
                        .padding(.vertical, 6)
                        Divider().overlay(Color.white.opacity(0.08))
                    }
                }
            }

            panel {
                Text("Security baseline").font(.headline)
                Text("Local state is stored in the app's Application Support directory with iOS file protection set to complete-until-first-authentication. A separate encrypted credential vault, Face ID gate, backups and permission audit system are not yet implemented.")
                    .font(.caption).foregroundStyle(ORCAStyle.muted)
            }
        }
    }

    private func page<Content: View>(_ title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(subtitle).font(.subheadline).foregroundStyle(ORCAStyle.muted)
                    content()
                }.padding()
            }
            .background(ORCAStyle.background)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func panel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(ORCAStyle.panel)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.white.opacity(0.07), lineWidth: 1))
    }

    private func statusPill(_ title: String) -> some View {
        Text(title).font(.caption2.weight(.semibold)).tracking(0.7)
            .padding(.horizontal, 11).padding(.vertical, 7)
            .background(ORCAStyle.panel).clipShape(Capsule())
            .foregroundStyle(ORCAStyle.muted)
    }

    private func statusColor(_ status: VerificationStatus) -> Color {
        switch status {
        case .verified: return .green
        case .supported: return .blue
        case .limited: return .orange
        case .unsupported: return .red
        case .unknown: return ORCAStyle.muted
        }
    }
}
