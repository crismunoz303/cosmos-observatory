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
            }
            .tint(ORCAStyle.red)
        }
        .preferredColorScheme(.dark)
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
        guard !state.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        state.sendMessage()
        messageFieldFocused = false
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

    private var agents: some View {
        page("Agent Workshop", subtitle: "Specialized agents and governance") {
            panel {
                Label("ORCA Core", systemImage: "brain.head.profile").font(.headline)
                Text("Coordinator and decision authority. Agent collaboration, permissions, and independent verification are not yet connected in this build.")
                    .font(.subheadline).foregroundStyle(ORCAStyle.muted)
            }
            panel {
                ForEach(["Research", "Coding", "Security", "Testing", "Systems", "Strategy"], id: \.self) { name in
                    HStack {
                        Text(name)
                        Spacer()
                        Text("Not configured").font(.caption).foregroundStyle(ORCAStyle.muted)
                    }
                    if name != "Strategy" { Divider().overlay(Color.white.opacity(0.08)) }
                }
            }
        }
    }

    private var tasks: some View {
        page("Task Center", subtitle: "Persistent work, approvals and progress") {
            ForEach(state.tasks) { task in
                panel {
                    Text(task.title).font(.headline)
                    Text(task.detail).font(.subheadline).foregroundStyle(ORCAStyle.muted)
                    Text(task.state.uppercased()).font(.caption2).foregroundStyle(ORCAStyle.red)
                    Text("Created \(task.createdAt.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption2).foregroundStyle(ORCAStyle.muted)
                }
            }
            panel {
                Text("Task records are now saved locally. Actual background execution and task scheduling are not yet connected.")
                    .font(.caption).foregroundStyle(ORCAStyle.muted)
            }
        }
    }

    private var models: some View {
        page("Model Manager", subtitle: "Model inventory and runtime readiness") {
            panel {
                Label("No local model installed", systemImage: "shippingbox").font(.headline)
                Text("Model discovery, import, format inspection, storage estimates, benchmarking and runtime installation are not yet implemented.")
                    .font(.subheadline).foregroundStyle(ORCAStyle.muted)
            }
            panel {
                Text("Execution policy").font(.headline)
                Text("One active local inference model at a time. Downloads, installs, replacements and removals require explicit approval.")
                    .font(.subheadline).foregroundStyle(ORCAStyle.muted)
            }
        }
    }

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
