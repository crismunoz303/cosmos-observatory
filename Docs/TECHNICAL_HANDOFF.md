# ORCA Technical Handoff
Last updated: 2026-12-11

## Repository and release
- Repository: crismunoz303/cosmos-observatory
- Active branch: orca-ipa-build
- Application: native SwiftUI iOS app; iPhone 16 Pro first target
- Project generator: XcodeGen
- CI: GitHub Actions on hosted macOS; unsigned IPA packaging
- Deployment target: iOS 17.0
- Release convention: ORCA-v0.4.0-BuildNNN.ipa; user signs with iOSGods.
- Preserve the five-signing-pushes-per-hour limit by batching meaningful updates.

## Previously verified baseline
- Earlier IPA installed on the user's iPhone; keyboard-dismissal fix was explicitly confirmed working.
- Build #8 (run 48713494816) compiled and packaged v0.2.0 Build 008 successfully. It did not contain the new Operations Center/model-library changes described below.
- Earlier build's chat still had no inference runtime. Do not describe it as AI-connected.

## Current source milestone v0.3.0 (CI/device verification pending)
- New ORCAAdvancedSystems.swift adds:
  - GGUF header inspector reading the 24-byte header (magic, version, tensor count, metadata count).
  - User-selected file import via iOS document picker, private copy into Application Support, catalog persistence, file size display, and explicit removal confirmation.
  - Persistent self-maintenance proposal records with risk labels, approve-for-development/reject actions, and audit events.
  - Operations Center UI documenting the change pipeline and permission boundaries.
- ORCARootView exposes Model Manager and Evolve/Operations as navigation destinations.
- Existing chat still reports the system limitation until an inference engine is actually integrated.
- No runtime package or inference engine has been linked yet. GGUF validation only confirms a basic file header; it does not inspect full architecture/tokenizer/license/modality metadata or prove runtime compatibility.
- File import copies the selected model into app-private storage; it does not move or delete the original. Direct USB inference is not claimed.
- Governance approval records permission to begin development only. It is not permission to deploy a new IPA. Native code replacement still requires a newly signed install under iOS rules.

## v0.4.0 workflow foundation in source (build/device verification pending)\n- `ORCAWorkflowSystems.swift` adds a persistent six-role agent profile registry with per-profile capability scope selections. Enabling a profile means configured only; it does not activate a tool-running agent.\n- The same file adds a separate persistent task ledger with task creation, status transitions (Queued, In progress, Awaiting approval, Blocked, Completed), result notes, and deletion.\n- First-device capability inspection can be explicitly run from Task Center; it records the number of probes reported Verified and clearly states that inference, USB direct inference, vision, and voice remain unverified.\n- Agent and task data use atomic JSON writes in Application Support with iOS file protection. This is not a replacement for the planned encrypted vault.\n- Root navigation now opens these functional workspaces instead of static agent/task placeholder lists.\n\n## Next development sequence
1. Run CI; resolve all compile/package errors before issuing any IPA.
2. Validate valid/invalid GGUF imports, persistence, deletion, and large-file storage behavior on iPhone 16 Pro.
3. Integrate and pin a maintained llama.cpp iOS runtime package; perform actual model load and prompt generation on device.
4. Add model metadata parsing (architecture, quantization, tokenizer, chat template, modality, license provenance, memory estimate).
5. Implement thermal/battery/context-aware model loading and single-active-model enforcement.
6. Add isolated code-change workspace, tests, diff review, independent verification, and separate development/deployment approvals.
7. Expand scoped permission enforcement, audit trail, security vault, diagnostics/test center, agent runtime, vision, voice, and native integrations.

## Release acceptance
- CI success, expected app bundle and IPA integrity.
- Device import test with a valid GGUF and a deliberately invalid file.
- Confirm imported model catalog survives force-close/relaunch; confirm removal deletes only ORCA's copy.
- Confirm old keyboard dismissal behavior remains intact.
- No model is called loaded or usable until real model load and generated-response tests pass on the iPhone.
- Record actual device results; do not infer them from CI.

## Known limitations
No connected local inference yet; no autonomous source editing or self-deployment; no complete permission enforcement, encrypted memory/credential vault, multi-agent runtime, vision/voice pipeline, USB direct inference, or full diagnostics workbench. iOS background execution and signing boundaries remain.


## v0.5.0 quality-first intelligence implementation
- Product decision: one premium cloud flagship and one carefully selected local flagship; specialists only when evaluation demonstrates a measurable advantage.
- `ORCAIntelligence.swift` adds an OpenAI-compatible HTTPS chat-completions client, user-configurable endpoint/model, Keychain credential storage, explicit cloud-processing permission, Online/Hybrid routing, and an Offline no-network path.
- The Intelligence tab is the provider configuration and consent surface. No API key is hard-coded or uploaded by the build.
- Cloud inference is real only after the user configures a valid provider endpoint/model/key and enables cloud processing. CI cannot verify the user's provider account or model entitlement.
- The local runtime is not yet connected. Imported GGUF files remain imported assets, not usable models. Next step is a pinned llama.cpp runtime integration, followed by on-device generation and quality/thermal evaluation.
- The cloud client currently uses non-streaming chat completions. Streaming, cancellation, richer multimodal routing, and independent model benchmarks remain follow-up work.

## v0.7.0 / Build 037 — identity and free-first web research
- Local and cloud system prompts now identify the assistant as ORCA, not the model publisher, and prohibit claims of tools/capabilities unless the app supplies verified results.
- `ORCAWebSearch.swift` adds a Tavily basic-search adapter, a dedicated Keychain credential, source result decoding (title, URL, snippet, publication date), and a separate Web Search settings screen.
- The chat accepts `/search <query>`; the app presents a per-query approval dialog before any network request. Cancel sends nothing. Offline mode blocks search. Only the approved query is sent; conversation history, memories, files, and images are excluded.
- Basic search is configured at one credit per request. A local calendar-month counter stops at 900 credits, below Tavily's currently published 1,000-credit free allowance. The implementation has no paid endpoint, paid fallback, automatic upgrade, or billing route. Provider plan changes and account-side billing configuration remain external risks; verify the key is on the free Researcher plan.
- Returned snippets and source URLs are shown in the conversation. If a local model is loaded, ORCA asks it to synthesize only the returned evidence and cite the exact supplied sources. If no local model is loaded, results remain visible without pretending a synthesis occurred.
- The search adapter is currently Tavily-backed; provider replacement is an architectural requirement, not yet a second implemented adapter.
- Build/device acceptance: configure a free key; test approval, cancellation, Offline block, usage counter, source rendering, local synthesis, and no-key behavior. CI compilation does not prove provider access or on-device network behavior.
- v0.5.0 release acceptance: CI compile/package; install on iPhone 16 Pro; verify settings persistence and Keychain behavior; test valid/invalid provider credentials; confirm Offline/permission-off sends no request; confirm Online/Hybrid produces a real provider response; retain keyboard dismissal.
