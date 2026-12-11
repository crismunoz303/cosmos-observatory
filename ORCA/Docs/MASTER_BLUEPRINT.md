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
- Vision and document understanding, local vision models where compatible, native OCR/PDF processing, and preservation of astrophotography originals.
- Explicitly activated voice, speech recognition/synthesis, interruptible conversations, and a consistent ORCA identity.
- Resource management, task tracking, diagnostics, self-repair, and the Developer & Diagnostics Center.
- Dark Red Chrome visual identity and an original ORCA eye.
- Modular architecture and four permanent governance records.

## Governance
The project is governed by four records: this Master Blueprint, Decision Register, Implementation & Verification Tracker, and Technical Handoff. No scope reduction or architectural reversal may be made silently. Proposed, implemented, built, automated-test-passed, and device-verified are distinct states.

## Current implementation note
The original blueprint's section 23 described a pre-implementation state. It is historical and superseded by the repository and build facts in TECHNICAL_HANDOFF.md. This does not imply the complete specification has been implemented.
