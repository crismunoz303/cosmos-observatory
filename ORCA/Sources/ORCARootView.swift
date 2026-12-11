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
                        statusPill("CORE: INITIALIZING")
                    }
                    panel {
                        HStack {
                            Label("Conversation", systemImage: "bubble.left.and.bubble.right")
                                .font(.headline)
                            Spacer()
                            Text("LOCAL UI").font(.caption2).foregroundStyle(ORCAStyle.muted)
                        }
                        ForEach(Array(state.conversation.enumerated()), id: \.offset) { entry in
                            let item = entry.element
                            HStack {
                                if item.1 { Spacer(minLength: 36) }
                                Text(item.0)
                                    .font(.subheadline)
                                    .padding(12)
                                    .background(item.1 ? ORCAStyle.red.opacity(0.22) : Color.white.opacity(0.07))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                if !item.1 { Spacer(minLength: 24) }
                            }
                            .id(entry.offset)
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
            .onChange(of: state.conversation.count) { _, count in
                guard count > 0 else { return }
                withAnimation(.easeOut(duration: 0.2)) {
                    scrollProxy.scrollTo(count - 1, anchor: .bottom)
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
        page("Agent Workshop", subtitle: "Specialized agents and governance")
        {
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
                }
            }
            panel {
                Text("Background execution is subject to iOS scheduling limits. Long-running tasks will require foreground execution or a separately approved external worker.")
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
        page("Control Center", subtitle: "System status, permissions and diagnostics") {
            panel {
                Text("Operating mode").font(.headline)
                Picker("Operating mode", selection: $state.mode) {
                    ForEach(ORCAMode.allCases) { mode in Text(mode.rawValue).tag(mode) }
                }
                .pickerStyle(.segmented)
            }
            panel {
                Text("Capability verification").font(.headline)
                capability("Device and OS", detail: "Device identity and OS version are available through iOS.", status: .supported)
                capability("Local model runtime", detail: "No runtime load/inference test has been performed.", status: .unknown)
                capability("USB model execution", detail: "Direct inference from external storage has not been tested.", status: .unknown)
                capability("Vision and document pipeline", detail: "Not yet implemented or tested.", status: .unknown)
            }
            panel {
                Text("Security baseline").font(.headline)
                Text("No Photos background scan. No automatic model downloads or deletions. External access and consequential actions must be explicitly authorized.")
                    .font(.subheadline).foregroundStyle(ORCAStyle.muted)
            }
            panel {
                Text("Build status").font(.headline)
                Text("Initial native shell. This is not yet the complete ORCA specification; unimplemented capabilities are identified rather than represented as working.")
                    .font(.subheadline).foregroundStyle(ORCAStyle.muted)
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

    private func capability(_ title: String, detail: String, status: VerificationStatus) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.subheadline.weight(.medium))
                Spacer()
                Text(status.rawValue.uppercased()).font(.caption2).foregroundStyle(status == .supported ? .green : ORCAStyle.red)
            }
            Text(detail).font(.caption).foregroundStyle(ORCAStyle.muted)
        }
        .padding(.vertical, 5)
    }
}
