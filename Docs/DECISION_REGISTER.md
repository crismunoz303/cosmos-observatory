# ORCA Decision Register
Last updated: 2026-12-11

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
| D-016 | Current keyboard-dismissal fix is confirmed working by user | Device-confirmed | Preserve behavior in future releases. |\n| D-017 | ORCA includes a governed self-maintenance and evolution subsystem | Confirmed | ORCA may inspect, propose, develop, and test improvements; consequential development and deployment remain separate approval gates. It may not silently replace its signed executable. |\n| D-018 | Model library imports user-selected GGUF files into private app storage | Confirmed | Preserve original Files/USB source; inspect file header; no claim of runtime compatibility until actual load/inference succeeds. |\n| D-019 | Release milestone advanced to v0.3.0 | Confirmed | Distinguish this grouped model-library and self-maintenance foundation from prior v0.2.0 builds. |

## Open technical decisions
- Which llama.cpp iOS integration and packaging approach best satisfies licensing, size, performance, and maintenance requirements.
- Whether MLX Swift adds meaningful value on iPhone 16 Pro after actual benchmark testing.
- Best secure-key and encrypted database design for the memory and credential vault.
- Whether USB direct model loading is reliable with the chosen runtime and file-provider behavior.
- Exact iOSGods signing/provisioning/entitlement constraints for the eventual IPA.

No open item authorizes reducing the confirmed project scope.


## 2026-12-11 — Quality-first model strategy
- Decision: ORCA uses one premium cloud flagship route and one carefully selected local flagship route. Model count is not a quality metric.
- Cloud model identity remains user-configurable so ORCA can use the strongest model the user's approved provider account actually exposes.
- Local model selection is limited to one active model and must be benchmarked on the iPhone 16 Pro for answer quality, memory footprint, latency, thermal behavior, and reliability.
- Specialist models are admitted only when task-specific evaluations show a meaningful advantage over the primary model.
- No automatic model downloads, credential transmission, or cloud conversation transmission without explicit user configuration/permission.
- No model is described as top-tier, loaded, or verified without reproducible evidence.

## 2026-12-11 — Free-first web research and identity
- Decision: ORCA's app identity is distinct from the underlying model/provider. The assistant must identify as ORCA and report the underlying model only from verified runtime metadata.
- Decision: Live web research is a separate replaceable service, not a claim inferred from model training or internet connectivity.
- Initial provider: Tavily Researcher free tier, subject to ongoing verification of its published terms. Current vendor pricing states 1,000 monthly API credits without a credit card; basic search is 1 credit per request.
- Cost boundary: ORCA locally stops basic search at 900 credits per calendar month, uses no advanced/extract/crawl endpoints, and has no paid fallback, auto-upgrade, or billing path. The local counter is a conservative client-side guard, not a provider guarantee.
- Consent: Every search query requires an explicit per-query approval. Only the approved query is transmitted; chat history, memory, files, and images are excluded. Offline mode blocks search.
- Search evidence is displayed with source titles, URLs, snippets, and publication dates when returned. A local model may synthesize the supplied evidence; no cloud LLM fallback is automatic.
- Provider abstraction/replacement remains required. Search availability or monthly limits must never restrict local model use.


## 2026-12-11 — Mandatory first-release visual understanding
- Decision: ORCA must let the user attach an image directly in chat, capture one with Camera, or select one from Photos/Files.
- Decision: ORCA must genuinely interpret the image and support follow-up questions with that image retained in the conversation. A text-only model, OCR-only result, or generic image classifier must not be represented as full visual understanding.
- Decision: Offline image understanding must use a compatible on-device vision model/runtime or a clearly disclosed native capability for the specific task. Cloud multimodal vision is allowed only after explicit approval for the specific image and destination.
- Privacy: no background Photos scanning, silent upload, hidden cloud fallback, or transmission of image-derived text without permission. Offline mode is a hard on-device boundary.
- Supported acceptance set: ordinary photographs, screenshots, diagrams, charts, code screenshots, scanned/document pages, and astrophotography. The user can ask follow-up questions without reattaching the image.
- Preservation: image analysis works on safe working copies; original user files, especially astrophotography captures, remain unchanged.
- Release gate: this capability is not complete until end-to-end image selection, actual vision inference, follow-up context, Offline isolation, and per-image cloud approval are tested on iPhone 16 Pro.


## 2026-12-11 — Mandatory first-release video understanding
- Decision: ORCA must accept video clips from Photos and Files and recordings captured with Camera, directly in chat, with preview and removal before sending.
- Decision: ORCA must interpret temporal content across a sequence of frames, including actions/events, changes, ordering, and timestamps where supported. A single poster frame or isolated image caption is not video understanding.
- Decision: the system must disclose frame sampling, duration/size limits, and analysis limitations. It must support follow-up questions about the submitted clip.
- Audio in video is a separate optional capability. ORCA must not claim to hear/transcribe it unless an audio-capable pipeline actually processed it.
- Privacy: Offline video analysis is on-device only. Cloud transmission of the clip or extracted frames/audio requires explicit per-clip approval. No silent upload, background Photos scanning, or hidden fallback.
- Preservation and resources: use temporary working copies, support cancellation, manage thermal/memory pressure, and never modify the original video.
- Release gate: test real video selection/recording, temporal analysis, timestamped/follow-up answers, Offline isolation, and per-clip cloud approval on iPhone 16 Pro.
