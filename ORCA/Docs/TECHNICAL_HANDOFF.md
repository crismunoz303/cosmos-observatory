# ORCA Technical Handoff
Last updated: 2026-12-10

## Repository
- Repository: crismunoz303/cosmos-observatory
- Active branch: orca-ipa-build
- Base commit before this development cycle: 6a6384f88a8571a3a9d1e77ec562077542a8abf2
- Application: native SwiftUI iOS app
- Project generator: XcodeGen
- CI: GitHub Actions on macOS; unsigned IPA packaging
- Target: iPhone 16 Pro; iOS deployment target currently iOS 17.0

## Current known baseline
The prior Build #6 compiled and packaged successfully. The user signed and installed it and confirmed the keyboard-dismissal behavior works. Build #6 is an early shell, not a complete AI system. It has no connected local inference runtime.

## This development cycle
Planned code changes:
- Codable conversation, task, memory, and capability records.
- Local Application Support JSON persistence with atomic writes and iOS file protection.
- Six-category user-managed memory entries with add/delete operations.
- Capability inspection using UIDevice, ProcessInfo, and filesystem APIs.
- Evidence and timestamps shown for each capability.
- Explicitly unknown status for untested inference, USB inference, vision model, and voice features.

These changes remain unverified until the GitHub Actions build and physical iPhone tests complete.

## Release discipline
- Signing is limited to five opportunities per hour; batch meaningful changes.
- Build unsigned artifacts in CI first.
- Use a unique versioned IPA filename: ORCA-vMAJOR.MINOR.PATCH-BuildNNN.ipa.
- Preserve earlier releases; do not overwrite.
- Record commit, workflow run, artifact, archive integrity, tests, and known limitations.
- User signing/install is the deployment gate.

## Next verification checklist
1. Confirm GitHub Actions build succeeds.
2. Confirm IPA archive integrity and expected bundle structure.
3. Install only when the user elects to spend a signing opportunity.
4. Send a message, close ORCA, reopen, and verify conversation persistence.
5. Add one memory in each intended category, close/reopen, and verify category/count/content persistence.
6. Delete a memory and verify it remains deleted after relaunch.
7. Refresh capability inspection and verify evidence/timestamps update.
8. Verify task records survive relaunch.
9. Confirm keyboard dismissal still works.
10. Record all actual results; do not infer device success from CI.

## Known limitations
- No llama.cpp or MLX inference integration yet.
- No model download/management engine.
- No agent runtime, voice pipeline, vision model pipeline, or USB direct inference.
- Current local JSON persistence is a foundation, not yet a complete encrypted/synced memory system or credential vault.
- iOS background execution restrictions remain.
