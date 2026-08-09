<p align="center">
  <img src="assets/ai-grc-mark.svg" width="620" alt="AI GRC Enterprise Trial">
</p>

<p align="center">
  A source-free, local-first evaluation portal for AI-assisted governance, risk, and compliance workflows.
</p>

<p align="center">
  <a href="https://github.com/mahmoud20138/AI-GRC-Enterprise-Trial/releases/tag/v1.3.2"><img alt="Release 1.3.2" src="https://img.shields.io/badge/release-v1.3.2-0d9488"></a>
  <img alt="Platform linux amd64" src="https://img.shields.io/badge/container-linux%2Famd64-155e75">
  <img alt="Source-free distribution" src="https://img.shields.io/badge/distribution-source--free-172a32">
  <img alt="Local-first" src="https://img.shields.io/badge/runtime-local--first-0f766e">
</p>

## A serious GRC trial, ready for a controlled company evaluation

AI GRC Enterprise Trial packages the application as a hardened Docker image so evaluation teams can explore the full browser experience without receiving the private application source. It starts in rules-only mode when no approved model is available and can discover a local Ollama installation or connect to an explicitly configured Ollama-compatible endpoint.

The trial is designed for security-conscious evaluations:

| Capability | Trial behavior |
|---|---|
| Deployment | Local Docker container on the evaluator's PC |
| Application access | Browser UI bound to `127.0.0.1` by default |
| AI mode | Rules-only mode or evaluator-selected Ollama endpoint |
| Model discovery | Reads available host Ollama model metadata; does not pull a model |
| Persistence | Named Docker volume `grc_data` |
| Container identity | Non-root runtime user |
| Runtime hardening | Read-only root filesystem, dropped capabilities, `no-new-privileges`, PID limit |
| Source delivery | Compiled runtime image; no application `.py` source in the release |
| Validation | Checks metadata, files, health, and checksums without invoking model inference |

## Requirements

- Windows 10 or Windows 11 with Docker Desktop, or Linux with Docker Engine.
- An x86-64/AMD64 CPU capable of running `linux/amd64` containers.
- At least 4 GB free memory for UI-only evaluation; model requirements are additional and depend on the selected Ollama model.
- At least 2 GB free disk space for the trial image, Docker overhead, and evaluation data.
- A current Edge, Chrome, Firefox, or Chromium browser.
- Ollama is optional for UI and rules-only evaluation.

This build is not an ARM64 image. Apple Silicon, Windows on ARM, and Linux ARM systems require compatible AMD64 emulation and are not part of the validated platform contract.

## Quick start

The verified trial archive is tracked directly in this repository. A normal clone, pull, or **Code > Download ZIP** includes the application archive and every launcher; no separate release download is required.

### Windows

1. Open [AI-GRC-Enterprise-Trial](https://github.com/mahmoud20138/AI-GRC-Enterprise-Trial).
2. Select **Code > Download ZIP**, then extract the ZIP to a normal local folder. Alternatively, clone the repository with Git.
3. Confirm `grc-simple-trial-1.3.2.tar.gz`, `run-windows.bat`, and `verify-release.ps1` are in the extracted root folder.
4. Start Docker Desktop and wait until `docker info` succeeds.
5. Right-click the extracted folder and choose **Open in Terminal**.
6. Run `powershell -NoProfile -ExecutionPolicy Bypass -File .\verify-release.ps1` and confirm it prints `PASS`.
7. Double-click `run-windows.bat` and keep the launcher window open.
8. Wait for the launcher to print the final loopback URL and open the browser UI.

The launcher keeps its window open, reports actionable failures, waits for application health, and opens `http://localhost:8000` only after the UI is ready. If port 8000 is occupied, it selects the next available port and prints the final URL.

### Linux

```bash
git clone https://github.com/mahmoud20138/AI-GRC-Enterprise-Trial.git
cd AI-GRC-Enterprise-Trial
chmod +x run-linux.sh verify-release.sh
./verify-release.sh
./run-linux.sh
```

The UI is available on the loopback interface printed by the launcher.

## Verify before running

Windows PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\verify-release.ps1 .\grc-simple-trial-1.3.2.tar.gz
```

Linux:

```bash
./verify-release.sh ./grc-simple-trial-1.3.2.tar.gz
```

Expected SHA-256:

```text
746574F6CB90057020EE844109687FB6BA915B9FEBEFE44C56CF0961C619915C
```

The machine-readable identity, byte size, image digest, and platform are in [`release/manifest.json`](release/manifest.json).

## Ollama modes

### Rules-only mode

No model is required. If the launcher cannot find a configured model, the application starts with `TRIAL_STUB_AI=1` so teams can inspect the interface and deterministic workflows without inference.

### Host Ollama model

The Windows launcher reads `http://127.0.0.1:11434/api/tags` and selects `GRC2-4b:latest` when available, otherwise the first reported local model. The Linux launcher probes reachability from the same Docker network boundary used by the application.

### Approved endpoint

Set the endpoint and model before launching:

```powershell
$env:TRIAL_STUB_AI = '0'
$env:TRIAL_LLM_BASE_URL = 'http://host.docker.internal:11434/v1'
$env:TRIAL_LLM_MODEL = 'your-approved-model:tag'
.\run-windows.ps1 .\grc-simple-trial-1.3.2.tar.gz
```

The endpoint operator controls model prompts, retention, and access. Review [`PRIVACY.md`](PRIVACY.md) before using any non-local endpoint.

## Operating the trial

```text
Stop:          docker stop grc-simple
Start again:   docker start grc-simple
View logs:     docker logs grc-simple
Remove app:    docker rm -f grc-simple
Remove data:   docker volume rm grc_data
```

Removing the container does not remove the named data volume. Removing `grc_data` is destructive and permanently deletes trial data.

## Evaluation boundaries

- Use synthetic or non-production evaluation data.
- Do not upload credentials, regulated records, customer evidence, or confidential control documentation.
- The trial is not represented as universally compatible with every PC.
- Compatibility is limited to the stated operating systems, Docker availability, and `linux/amd64` platform.
- Compiled packaging reduces source exposure but cannot guarantee protection against a determined reverse-engineering effort.
- Production deployment, identity integration, centralized secrets, backup policy, monitoring, and formal support require a separate production readiness review.

## Enterprise evaluation resources

- [Installation and troubleshooting](docs/INSTALLATION.md)
- [Architecture and trust boundaries](docs/ARCHITECTURE.md)
- [Enterprise evaluation checklist](docs/ENTERPRISE-EVALUATION.md)
- [Privacy model](PRIVACY.md)
- [Security policy](SECURITY.md)
- [Support policy](SUPPORT.md)
- [Trial license](LICENSE.md)
- [Release history](CHANGELOG.md)

## Distribution statement

This public repository intentionally contains the compiled source-free trial archive, launch and verification scripts, customer documentation, and release metadata only. The application source, private development history, customer data, local models, and internal engineering materials are not distributed here.

Copyright (c) 2026 Mahmoud Ali. All rights reserved.
<!-- product-proof:start -->
## Public proprietary evaluation build

AI GRC Enterprise Trial is a **publicly available proprietary evaluation build** for controlled proof-of-concept review. The repository is public so evaluators can obtain the packaged trial, documentation, launchers, and integrity metadata; the application source code is intentionally excluded.

## What this POC demonstrates

- Framework and control management
- GRC assessment workflows
- Evidence organization and review
- Risk and compliance record management
- Optional AI-assisted analysis using an evaluator-approved, locally controlled Ollama-compatible model
- Rules-only operation when no approved AI model is available
- Traceable outputs that remain subject to human review and approval

## Product tour

These are captures of the working evaluation application, not mockups.

### Governance and risk dashboard

![Governance, risk, and compliance dashboard](assets/screenshots/grc-dashboard.png)

Consolidated governance ownership, residual-risk indicators, compliance evidence status, and decisions requiring attention.

### Framework and control scoping

![Framework library and control scoping workflow](assets/screenshots/framework-controls.png)

Select a reference framework, review its controls, and define the control scope for an assessment.

### Evidence organization and review

![Evidence upload and organization workflow](assets/screenshots/evidence-workflow.png)

Organize supported evidence files and retain their relationship to the assessment workflow for reviewer inspection.

### Generated analysis and traceable findings

![Traceable generated assessment findings](assets/screenshots/assessment-findings.png)

Review generated findings against the matched requirement, source file, match rationale, and supporting quote. The captured walkthrough uses rules-only mode, so it does not require or imply a running model. Evaluators can separately configure an approved local Ollama-compatible model for AI-assisted comparison.

## Evaluation and security posture

This project uses **security-conscious local evaluation packaging**. Local-only behavior depends on the evaluator's selected provider, network controls, Docker configuration, and model runtime. Rules-only mode makes no model calls; an external provider configuration may transmit data outside the evaluator's environment.

The evaluation build is not represented as production-hardened, bank-ready, or suitable for production deployment without the customer's own architecture, security, privacy, and compliance review.

## Proprietary evaluation license

This is not an open-source distribution. The proprietary evaluation license grants limited evaluation rights and restricts production use, redistribution, commercial hosting, and reverse engineering. Review [LICENSE](LICENSE) before installing or sharing the trial package.

<!-- product-proof:end -->
