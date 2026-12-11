# ORCA Implementation & Verification Tracker
Last updated: 2026-12-10
Legend: Planned / In progress / Implemented / Built / Automated test passed / Device verified / Limited / Blocked.

| Requirement ID | Requirement | Current status | Evidence / acceptance test |
|---|---|---|---|
| ORCA-PLAT-001 | Native SwiftUI app shell | Built; device installed | GitHub Actions unsigned IPA build #6; user installed signed IPA. |
| ORCA-UI-001 | Keyboard dismisses after sending | Device verified | User explicitly confirmed it works on iPhone. |
| ORCA-MEM-001 | Persistent conversation and task records | In progress in this change | App relaunch must retain records; not yet built or device tested. |
| ORCA-MEM-002 | Six-category memory records with provenance | In progress in this change | Add, categorize, persist, review, delete; relaunch persistence test pending. |
| ORCA-CAP-001 | Live device/OS, storage, thermal, Low Power Mode inspection | In progress in this change | Values read from iOS APIs; verify refresh and timestamps on iPhone. |
| ORCA-CAP-002 | Runtime/model load and inference verification | Planned | Requires runtime integration and actual model test. |
| ORCA-STOR-001 | USB file access and transfer | Planned | Requires document-picker workflow and physical USB test. |
| ORCA-CORE-001 | Central ORCA coordinator | Planned | Current interface is not an inference coordinator. |
| ORCA-SEC-001 | Encrypted memory and credential vault | Planned | Current file protection is not equivalent to a complete encrypted vault. |
| ORCA-AGENT-001 | Governed multi-agent execution | Planned | No agent runtime connected. |
| ORCA-VISION-001 | Vision/document pipeline | Planned | No model inference pipeline connected. |
| ORCA-VOICE-001 | Voice input/output | Planned | No end-to-end voice pipeline. |
| ORCA-TASK-001 | Task execution and background scheduler | Planned | Task records are not task execution. |
| ORCA-DIAG-001 | Diagnostics and testing center | In progress in this change | Live capability evidence is an initial subsystem only. |
| ORCA-REL-001 | Versioned release artifact and build provenance | In progress | Workflow currently emits a generic IPA name; release naming update pending. |

## Verification rules
A successful compile is not a device test. A visible screen is not a working subsystem. A status is Verified only when the specified test has actually passed and its evidence/date are recorded. Any failed or unavailable test must remain Limited or Unknown.
