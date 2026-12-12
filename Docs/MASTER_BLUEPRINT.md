# ORCA Master Blueprint
Version: 1.0 (authoritative)
Target: Native Swift iOS application for iPhone 16 Pro
Status: Foundational specification; implementation is in progress.

This document records the governing scope. The full user-authored 23-section blueprint supplied in the project conversation on 2026-12-10 is authoritative. No requirement is removed by this implementation record.

## Mission and platform
ORCA is a personal AI operating system, not a chatbot. It coordinates independent models, memory, agents, tools, authorized integrations, tasks, verification, and user-approved improvements. The first target is a new native Swift iOS application for iPhone 16 Pro, delivered as an IPA and signed by the user through the iOSGods service. Offline-first is the initial operating posture, with Offline, Online, and Hybrid modes.

## Model and runtime independence
Apple Foundation Models are not a required intelligence provider. llama.cpp is the primary candidate local runtime; MLX Swift is an optional additional runtime. Only one local inference model is active at a time. Model discovery, inspection, import, download, installation, switching, archive, removal, benchmarking, and replacement recommendations remain user-controlled and approval-gated.

## Mandatory system scope
The full blueprint includes:
- Capability detection and actual compatibility verification with Verified, Supported, Limited, Unsupported, and Unknown states, evidence, and timestamps.
- Internal and user-authorized USB storage, transfer recovery, model library management, and explicit testing of direct USB inference.
- ORCA Core, specialized agents, constructive disagreement, independent verification, task execution, and scoped approvals.
- Proactive discovery, mistake/root-cause analysis, verified lessons, and a strategy library.
- Six model-independent memory layers: conversational, personal, project, knowledge library, operational, and learned.
- Security, Face ID/passcode lock, encrypted memory, credential vault, permissions, audit history, emergency lockdown, and backups.
- Files, Camera, Calendar, Reminders, Share Sheet, and Notifications; no unrestricted device scan or background Photos scan.
- **Mandatory first-release image input and visual understanding:** users can attach an image in chat, take a Camera image, or select an image from Photos/Files; ORCA must actually interpret the visual content, support follow-up questions with the image retained in conversation context, and clearly disclose unsupported formats or unavailable vision capability. Use a genuinely image-capable local model/runtime for Offline mode and compatible multimodal cloud processing only after explicit per-request approval. Native Vision OCR/classification and PDFKit are complementary tools, not substitutes for general visual reasoning. Never claim to see an image that was not successfully provided or analyzed. No image or extracted content may leave the device without explicit permission. Preserve original astrophotography pixels; analysis must not modify source images.
- Explicitly activated voice, speech recognition/synthesis, interruptible conversations, and a consistent ORCA identity.
- Resource management, task tracking, diagnostics, self-repair, and the Developer & Diagnostics Center.
- Dark Red Chrome visual identity and an original ORCA eye.
- Modular architecture and four permanent governance records.

## Governance
The project is governed by four records: this Master Blueprint, Decision Register, Implementation & Verification Tracker, and Technical Handoff. No scope reduction or architectural reversal may be made silently. Proposed, implemented, built, automated-test-passed, and device-verified are distinct states.

## Current implementation note
The original blueprint's section 23 described a pre-implementation state. It is historical and superseded by the repository and build facts in TECHNICAL_HANDOFF.md. This does not imply the complete specification has been implemented.


## Mandatory first-release acceptance: image input and visual understanding

This is required functionality, not a future placeholder.

1. **Bring an image into chat:** attach from the Photos picker or Files picker, or capture with the Camera. The user must see a preview and be able to remove/replace the attachment before sending.
2. **Actually interpret it:** ORCA must pass image content to a verified image-capable model/runtime or an explicitly approved multimodal cloud endpoint. OCR, metadata extraction, or generic image labels alone do not satisfy general image-understanding acceptance.
3. **Ask about it conversationally:** after submission, the image remains associated with that conversation turn so the user can ask follow-up questions without reattaching it. Persist image references safely and handle unavailable/deleted source files honestly.
4. **Supported content:** photographs, screenshots, diagrams, charts, code screenshots, scanned pages, and astrophotography images. PDF/document page rendering and OCR complement, but do not replace, image understanding.
5. **Honesty and evidence:** capability inspection must distinguish image selection, native OCR, local vision inference, and cloud vision inference. Each is independently reported as Verified, Supported, Limited, Unsupported, or Unknown with evidence. A text-only model must never claim to have viewed an image.
6. **Privacy boundary:** Offline mode is strictly on-device. Online/Hybrid cloud vision requires explicit, visible approval identifying the image and destination before transmission. No silent upload, background Photos scan, or hidden fallback.
7. **Resource handling:** resize/prepare working copies without modifying originals; manage memory, thermal state, and cancellation. Keep the user's original astrophotography files untouched.
8. **Release gate:** first release cannot be marked complete until a real image is attached on iPhone 16 Pro, interpreted by the selected vision route, followed by a grounded follow-up question, and privacy/offline behavior is tested.


## Mandatory first-release video input and temporal understanding

Video support is also required in the first release. It is not satisfied by accepting a video filename or displaying a poster frame.

1. **Bring video into chat:** select a video from Photos or Files, or record one with Camera. Show a preview, duration, and file details; allow cancel/removal before sending.
2. **Understand the clip over time:** ORCA must analyze the sequence of visual content, not just one thumbnail. It should identify relevant events, actions, changes, ordering, and timestamps where supported, and answer follow-up questions about what happens in the clip.
3. **Frame strategy:** use a documented, resource-aware frame sampling or video-capable model pipeline. Preserve temporal ordering and timestamps; disclose sampling limits and do not imply every frame was examined when only samples were analyzed.
4. **Audio is a separate capability:** if the clip contains audio, audio transcription/understanding is optional and must be explicitly disclosed. Do not claim to hear or transcribe audio unless an audio-capable path actually processed it. Cloud transmission of video or its extracted frames/audio requires explicit approval identifying the data and destination.
5. **Privacy and modes:** Offline mode must keep video/frame/audio analysis on-device. Online/Hybrid must not upload a clip or extracted media without explicit per-clip approval. No background Photos scanning or hidden cloud fallback.
6. **Resource and preservation:** support cancellation, duration/size limits with clear explanations, thermal/memory-aware processing, and temporary working copies. Never modify the original video.
7. **Release gate:** first release is not complete until a real video is selected/recorded on iPhone 16 Pro, temporal content is analyzed, a timestamped/follow-up question is answered accurately, and Offline/cloud-consent behavior is verified.
