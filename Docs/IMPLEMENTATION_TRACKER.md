# ORCA Implementation & Verification Tracker
Last updated: 2026-12-11
Legend: Planned / In progress / Implemented in source / Built / Automated test passed / Device verified / Limited / Blocked.

| Requirement ID | Requirement | Current status | Evidence / acceptance test |
|---|---|---|---|
| ORCA-PLAT-001 | Native SwiftUI app shell | Built; device installed | Earlier unsigned IPA was signed and installed; current source build pending. |
| ORCA-UI-001 | Keyboard dismisses after sending | Device verified | User explicitly confirmed the fix on iPhone; preserve in all releases. |
| ORCA-MEM-001 | Persistent conversation and task records | Implemented in source; device test pending | Codable records saved atomically in Application Support; relaunch test required. |
| ORCA-MEM-002 | Six-category memory records with provenance | Implemented in source; device test pending | Add, categorize, persist, review, delete; relaunch persistence test required. |
| ORCA-CAP-001 | Live device/OS, storage, thermal, Low Power Mode inspection | Implemented in source; device test pending | Live values read from iOS APIs with evidence and timestamps. |
| ORCA-CAP-002 | Runtime/model load and inference verification | Planned | GGUF header inspection is not runtime compatibility or inference. Requires actual llama.cpp load and prompt test on iPhone. |
| ORCA-MODEL-001 | User-selected GGUF import and local inventory | Implemented in source; build/device test pending | Files picker, GGUF magic/version/header validation, private copy, catalog persistence, explicit removal confirmation. Verify with valid and invalid GGUF files and relaunch. |
| ORCA-MODEL-002 | Model architecture/tokenizer/modality/license inspection | Planned | Header inspector currently reads only version, tensor count, and metadata-entry count; deeper metadata parsing is required. |
| ORCA-CORE-001 | Central ORCA coordinator | Planned | No inference-backed coordinator yet. |
| ORCA-EVOL-001 | Self-maintenance proposal and change-governance center | Implemented in source; build/device test pending | Create/review proposals, owner approval for development, rejection, risk label, persistent audit events. Does not autonomously edit source. |
| ORCA-EVOL-002 | Autonomous source modification, isolated tests, CI/release preparation | Planned | Requires sandboxed code workspace, repository authorization, tests, independent review, and deployment approval. |
| ORCA-PERM-001 | Scoped permission governance and audit foundation | Limited foundation implemented in source; build/device test pending | Operations Center displays per-capability approval boundaries and records governance actions; actual runtime permission enforcement remains planned. |
| ORCA-STOR-001 | USB file access and transfer | Planned | Model picker supports user-selected file URLs; physical USB import, interruption recovery, and direct USB inference remain unverified. |
| ORCA-SEC-001 | Encrypted memory and credential vault | Planned | Current file protection is not equivalent to a complete encrypted vault. |
| ORCA-AGENT-001 | Governed multi-agent execution | Limited configuration foundation implemented; execution planned | Six persistent agent profiles can be configured/disabled and capability scopes edited. No inference-backed agent runtime or tool execution is connected. |
| ORCA-VISION-001 | Vision/document pipeline | Planned | No model inference pipeline connected. |
| ORCA-VOICE-001 | Voice input/output | Planned | No end-to-end voice pipeline. |
| ORCA-TASK-001 | Task Center lifecycle | Implemented in source; build/device test pending | Persistent task ledger supports create, start, awaiting approval, blocked, resume, complete, delete; manual transitions are explicitly not automated execution. A live device capability inspection action records probe evidence. Background scheduler/agent execution remain planned. |
| ORCA-DIAG-001 | Developer & Diagnostics Center | Limited foundation implemented in source; build/device test pending | Operations Center entry point and governance audit are present; full system inspector, test runner, model lab, code workshop, and self-repair center remain planned. |
| ORCA-REL-001 | Versioned release artifact and build provenance | Implemented in workflow | Versioned IPA naming and artifact retention are configured; record each actual run, artifact, digest, and archive verification. |

## Verification rules
A successful compile is not a device test. A visible screen is not a working subsystem. A GGUF header check is not proof a model can load. A proposal approval is not deployment approval. A status is Verified only when its specified test passes and evidence/date are recorded. Untested capabilities remain Limited or Unknown.

| ORCA-AI-001 | Quality-first model portfolio: one cloud flagship, one local flagship, specialists only on evidence | Decision approved; architecture in progress | Model admission requires quality, reliability, latency, memory, thermal, and task-specific evidence. |
| ORCA-AI-002 | OpenAI-compatible cloud chat inference with configurable endpoint/model and Keychain credential | Implemented in source; CI and provider/device test pending | Configure HTTPS endpoint, exact model ID, API key; explicitly enable cloud permission; send a prompt in Online/Hybrid mode; verify real provider response and error handling. |
| ORCA-AI-003 | Cloud data-transmission consent and offline isolation | Implemented in source; device test pending | With permission off or Offline mode, confirm no HTTP request occurs. With permission on and Online/Hybrid, confirm request uses configured endpoint/model. |
| ORCA-AI-004 | llama.cpp local flagship runtime and real GGUF inference | Planned / integration next | Import compatible GGUF, load one active model, generate a response on iPhone 16 Pro, unload safely, measure memory/thermal/latency. Header inspection alone is insufficient. |
| ORCA-AI-005 | Model quality evaluation and admission gate | Planned | Maintain repeatable reasoning, coding, factuality, instruction-following, and task-specific tests; record model/version, prompt set, score, latency, memory, and device conditions. |
| ORCA-WEB-001 | Real web search with provider-independent service boundary | Implemented in source; CI/device test pending | Tavily basic search adapter returns source title, URL, snippet, and publication date when supplied. Verify a live request with a free Researcher key. |
| ORCA-WEB-002 | Explicit per-query search approval and offline isolation | Implemented in source; CI/device test pending | Chat command `/search <query>` opens approval dialog; only the exact approved query is transmitted. Offline mode blocks it. Confirm no request on Cancel or Offline. |
| ORCA-WEB-003 | $0 search guard and no paid fallback | Implemented in source; provider-account test pending | Local monthly ceiling 900 credits, basic-only requests, no paid endpoints/fallback/upgrade. Verify free-plan account behavior and counter persistence. |
| ORCA-AI-006 | ORCA app identity and truthful capability claims | Implemented in local and cloud system prompts; device test pending | Ask “Who are you?” and “Can you browse?” Verify ORCA identity, model identity only if verified, and no false tool claims. |
