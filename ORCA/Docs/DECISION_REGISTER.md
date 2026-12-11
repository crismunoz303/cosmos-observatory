# ORCA Decision Register
Last updated: 2026-12-10

| ID | Decision | Status | Rationale / constraint |
|---|---|---|---|
| D-001 | Native Swift/SwiftUI iOS application; iPhone 16 Pro first target | Confirmed | Primary product target. |
| D-002 | User signs and installs unsigned IPA through iOSGods | Confirmed | User controls signing and installation. Signing validity and entitlements still require verification. |
| D-003 | Offline-first architecture with Offline, Online, and Hybrid modes | Confirmed | Remote services remain optional and permission-controlled. |
| D-004 | No mandatory Apple Foundation Models dependency | Confirmed | Preserve model independence. |
| D-005 | llama.cpp primary candidate; MLX Swift optional | Confirmed direction | Runtime compatibility must be tested on-device. |
| D-006 | One active local inference model at a time | Confirmed | Resource and thermal management. |
| D-007 | Six memory layers, model-independent | Confirmed | Memory must survive model changes. |
| D-008 | USB storage support is required; direct USB inference must be tested | Confirmed | External archive does not imply direct inference support. |
| D-009 | User approval required for consequential model, permission, code, and deployment actions | Confirmed | User retains final authority. |
| D-010 | Agents may challenge one another and ORCA Core; evidence decides | Confirmed | No automatic consensus or yes-man behavior. |
| D-011 | No Photos background scanning or unrestricted device scanning | Confirmed | Explicit user selection and permissions. |
| D-012 | Astrophotography originals must be preserved; no generative modifications | Confirmed | Protect captured source data. |
| D-013 | Five signing opportunities per hour; batch meaningful releases | Confirmed | Unsigned CI builds do not require user signing. |
| D-014 | Versioned, distinguishable IPA filenames; retain prior releases | Confirmed | Avoid ambiguity and unnecessary reinstalls. |
| D-015 | Laptop and prior OpenClaw/Ollama setup are not current ORCA dependencies | Confirmed | iPhone-first scope. |
| D-016 | Current keyboard-dismissal fix is confirmed working by user | Device-confirmed | Preserve behavior in future releases. |

## Open technical decisions
- Which llama.cpp iOS integration and packaging approach best satisfies licensing, size, performance, and maintenance requirements.
- Whether MLX Swift adds meaningful value on iPhone 16 Pro after actual benchmark testing.
- Best secure-key and encrypted database design for the memory and credential vault.
- Whether USB direct model loading is reliable with the chosen runtime and file-provider behavior.
- Exact iOSGods signing/provisioning/entitlement constraints for the eventual IPA.

No open item authorizes reducing the confirmed project scope.
