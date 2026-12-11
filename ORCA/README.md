# ORCA iOS

Native SwiftUI project and GitHub Actions unsigned IPA build. The application is an early functional foundation; it is not yet the complete ORCA system and does not yet include a connected local inference runtime.

## Build and release

GitHub Actions builds on hosted macOS with XcodeGen. Pushes to `orca-ipa-build` trigger an unsigned iOS build. The workflow verifies the IPA archive and uploads a uniquely named artifact.

Release filename convention: `ORCA-vMAJOR.MINOR.PATCH-BuildNNN.ipa`.

The current development milestone is v0.2.0. The build number is the GitHub Actions workflow run number, zero-padded to three digits. Never overwrite a previous release artifact.

The user signs and installs the unsigned IPA through their chosen iOSGods signing process. A successful CI build does not establish physical-device functionality; device acceptance tests remain required.

## Current foundation

- Codable conversation and task records.
- Six-category user-managed memory records.
- Local Application Support persistence with atomic writes and iOS file protection.
- Live device, storage, thermal, Low Power Mode, and file-access inspection.
- Evidence and timestamps for capability results.

No local inference runtime, complete encrypted memory system, credential vault, agent runtime, vision model, voice pipeline, or USB direct inference is claimed as complete.
