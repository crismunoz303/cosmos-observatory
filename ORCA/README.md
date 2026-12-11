# ORCA iOS

Native SwiftUI personal AI system for iPhone 16 Pro. The repository is an evolving foundation governed by ORCA/Docs/MASTER_BLUEPRINT.md and the four permanent project records. A successful build is not proof of device functionality.

## Build and release

GitHub Actions builds on hosted macOS with XcodeGen. Pushes to `orca-ipa-build` trigger an unsigned iOS build. The workflow verifies the IPA archive and uploads a uniquely named artifact.

Release filename convention: `ORCA-vMAJOR.MINOR.PATCH-BuildNNN.ipa`. The current milestone remains v0.2.0. The user signs and installs through iOSGods. Preserve previous artifacts and batch changes to respect the user's five-signing-pushes-per-hour limit.

## Implemented source foundations

- Codable conversation, task, and six-category memory records with local persistence.
- Live device, storage, thermal, Low Power Mode, and file-access inspection with evidence.
- User-selected GGUF import, basic header validation, private model copies, and local inventory.
- Self-maintenance proposal workflow, owner approval for development, risk labels, and a persistent governance audit.
- Operations Center describing permission boundaries and the required change/deployment gates.
- Existing keyboard-dismissal behavior confirmed by the user on an earlier installed build.

## Not yet complete

- No local inference runtime is connected; the app must not claim generated AI responses.
- GGUF header inspection is not complete model metadata/compatibility analysis.
- No autonomous source editing, sandboxed self-repair, or self-deployment yet.
- No complete permission enforcement, encrypted memory/credential vault, multi-agent runtime, vision/voice pipeline, or USB direct inference.
- CI success proves compilation and packaging only; device tests are required.
