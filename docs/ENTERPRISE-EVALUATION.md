# Enterprise Evaluation Guide

Use this guide to run a repeatable, low-risk company evaluation.

## Phase 1: Approval and setup

- [ ] Assign an evaluation owner and technical operator.
- [ ] Confirm the host is an approved x86-64 Windows or Linux evaluation device.
- [ ] Confirm Docker use is permitted by endpoint and virtualization policy.
- [ ] Decide whether the evaluation is rules-only or uses an approved Ollama endpoint.
- [ ] Create synthetic GRC records; do not use production or regulated data.
- [ ] Record the release version, SHA-256, and OCI image digest.

## Phase 2: Integrity and startup

- [ ] Verify `grc-simple-trial-1.3.2.tar.gz` with the platform verification script.
- [ ] Confirm the UI binds to `127.0.0.1` and is not exposed to the LAN.
- [ ] Confirm the container reports healthy before opening the UI.
- [ ] Record the selected host port and container name.
- [ ] Confirm rules-only mode works before testing a model endpoint.

## Phase 3: Product review

- [ ] Walk through the guided GRC experience with synthetic records.
- [ ] Review available configuration and model-selection controls.
- [ ] Confirm page navigation, validation feedback, and persistence after restart.
- [ ] Review generated or matched results for traceability and human oversight.
- [ ] Capture redacted screenshots needed for internal approval.

## Phase 4: Optional model evaluation

- [ ] Approve the Ollama host, model, version, and data boundary.
- [ ] Confirm the Docker container can reach only the intended endpoint.
- [ ] Use synthetic prompts with no credentials or confidential evidence.
- [ ] Evaluate output quality, consistency, refusal behavior, and reviewer workflow.
- [ ] Treat model output as assistance, not as a final legal, audit, or compliance decision.

## Phase 5: Operational review

- [ ] Stop and restart the container; confirm expected data persistence.
- [ ] Review redacted logs and diagnostic clarity.
- [ ] Review CPU, memory, disk, and model resource use on the evaluation PC.
- [ ] Confirm Docker Desktop and WSL 2 can be stopped after the trial on Windows.
- [ ] Document requirements for production identity, backup, monitoring, and support.

## Phase 6: Closeout

- [ ] Export only approved, non-confidential evaluation evidence.
- [ ] Remove the container when no longer required.
- [ ] Remove `grc_data` when evaluation data must be destroyed.
- [ ] Remove the image and downloaded release archive according to company policy.
- [ ] Record the decision, gaps, owners, and required production controls.

## Decision record

| Decision area | Result | Owner | Evidence |
|---|---|---|---|
| Installation and compatibility |  |  |  |
| Security and privacy |  |  |  |
| GRC workflow fit |  |  |  |
| Model governance |  |  |  |
| Operations and support |  |  |  |
| Production readiness |  |  |  |
