# ORCA Technical Handoff
Last updated: 2026-12-11

## Repository and release
- Repository: crismunoz303/cosmos-observatory
- Active branch: orca-ipa-build
- Application: native SwiftUI iOS app; iPhone 16 Pro first target
- Project generator: XcodeGen
- CI: GitHub Actions on hosted macOS; unsigned IPA packaging
- Deployment target: iOS 17.0
- Release convention: ORCA-v0.2.0-BuildNNN.ipa; user signs with iOSGods.
- Preserve the five-signing-pushes-per-hour limit by batching meaningful updates.

## Previously verified baseline
- Earlier IPA installed on the user's iPhone; keyboard-dismissal fix was explicitly confirmed working.
- Build #8 (run 48713494816) compiled and packaged v0.2.0 Build 008 successfully. It did not contain the new Operations Center/model-library changes described below.
- Earlier build's chat still had no inference runtime. Do not describe it as AI-connected.

## Current source milestone (new source; CI/device verification pending)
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

## Next development sequence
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
