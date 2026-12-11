# ORCA Implementation & Verification Tracker
Last updated: 2026-12-10 (local project date)
Legend: Planned / In progress / Implemented / Built / Automated test passed / Device verified / Limited / Blocked.

| Requirement ID | Requirement | Current status | Evidence / acceptance test |
|---|---|---|---|
| ORCA-PLAT-001 | Native SwiftUI app shell | Built; device installed | GitHub Actions unsigned IPA build #6; user installed signed IPA. |
| ORCA-UI-001 | Keyboard dismisses after sending | Device verified | User explicitly confirmed it works on iPhone. |
| ORCA-MEM-001 | Persistent conversation and task records | Implemented; CI build #7 passed; device test pending | Codable records saved atomically in Application Support; app relaunch test required. |
| ORCA-MEM-002 | Six-category memory records with provenance | Implemented; CI build #7 passed; device test pending | Add, categorize, persist, review, delete; relaunch persistence test required. |
| ORCA-CAP-001 | Live device/OS, storage, thermal, Low Power Mode inspection | Implemented; CI build #7 passed; device test pending | Live values read from iOS APIs on launch/refresh; each result includes evidence and timestamp. |
| ORCA-CAP-002 | Runtime/model load and inference verification | Planned | Requires runtime integration and actual model test. |
| ORCA-STOR-001 | USB file access and transfer | Planned | Requires document-picker workflow and physical USB test. |
| ORCA-CORE-001 | Central ORCA coordinator | Planned | Current interface is not an inference coordinator. |
| ORCA-SEC-001 | Encrypted memory and credential vault | Planned | Current file protection is not equivalent to a complete encrypted vault. |
| ORCA-AGENT-001 | Governed multi-agent execution | Planned | No agent runtime connected. |
| ORCA-VISION-001 | Vision/document pipeline | Planned | No model inference pipeline connected. |
| ORCA-VOICE-001 | Voice input/output | Planned | No end-to-end voice pipeline. |
| ORCA-TASK-001 | Task execution and background scheduler | Planned | Task records are not task execution. |
| ORCA-DIAG-001 | Diagnostics and testing center | Limited foundation implemented; CI build #7 passed | Live capability evidence is an initial subsystem only; full diagnostics suite remains planned. |
| ORCA-REL-001 | Versioned release artifact and build provenance | Implemented in release workflow; v0.2.0 build pending | Workflow now names the IPA ORCA-v0.2.0-BuildNNN. Preserve artifacts and record commit/run/digest. |

## Verification rules
A successful compile is not a device test. A visible screen is not a working subsystem. A status is Verified only when the specified test has actually passed and its evidence/date are recorded. Any failed or unavailable test must remain Limited or Unknown.
