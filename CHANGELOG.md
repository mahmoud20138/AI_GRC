# Changelog

All customer-visible changes to AI GRC Enterprise Trial are recorded here.

## [1.3.2] - 2026-08-09

### Added

- Professional source-free enterprise trial portal.
- Windows launcher that keeps failures visible, discovers host Ollama models, validates ports, waits for health, and opens the UI only when ready.
- Linux launcher with container-boundary Ollama reachability detection and application health checks.
- Rules-only startup when an approved model is unavailable.
- SHA-256 verification scripts and machine-readable release manifest.
- Local-first privacy, security, installation, support, and enterprise evaluation guidance.
- Automated repository gate for source files, secrets, private data, and inconsistent release metadata.

### Security

- Loopback-only host port binding.
- Non-root runtime image.
- Read-only root filesystem with bounded temporary storage.
- Dropped Linux capabilities, `no-new-privileges`, init process, and PID limit.
- Application source omitted from the runtime image and public repository.

### Validated

- 510 automated application tests passed before release packaging.
- Container health and UI startup validated without requiring model inference.
- Approved artifact SHA-256 and OCI image digest recorded in `release/manifest.json`.
- Container dependency scan reported no critical, high, medium, or low vulnerabilities at the time of release validation.
