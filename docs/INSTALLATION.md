# Installation and Troubleshooting

## 0. Get the complete trial folder

The source-free image archive is stored directly in this repository. Choose either method:

**Browser method:** Open [AI-GRC-Enterprise-Trial](https://github.com/mahmoud20138/AI-GRC-Enterprise-Trial), select **Code > Download ZIP**, and extract the ZIP to a writable local folder.

**Git method:**

```text
git clone https://github.com/mahmoud20138/AI-GRC-Enterprise-Trial.git
cd AI-GRC-Enterprise-Trial
```

Future updates require only `git pull` when the folder was cloned. The archive, launchers, verification scripts, and documentation arrive together.

## 1. Preflight

Confirm all items before installation:

- The host is Windows 10/11 x86-64 or Linux x86-64.
- Docker Desktop or Docker Engine is installed and running.
- The current user can run `docker info` successfully.
- At least 4 GB memory and 2 GB disk are free for UI-only evaluation.
- Port 8000 or a nearby loopback port is available.
- The release archive and launcher files are in the same folder.

## 2. Verify the release

Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\verify-release.ps1 .\grc-simple-trial-1.3.2.tar.gz
```

Linux:

```bash
chmod +x verify-release.sh run-linux.sh
./verify-release.sh ./grc-simple-trial-1.3.2.tar.gz
```

Do not run the archive if verification fails.

## 3. Start on Windows

Double-click `run-windows.bat`, or start from PowerShell:

```powershell
.\run-windows.ps1 .\grc-simple-trial-1.3.2.tar.gz
```

The launcher performs these steps:

1. Checks Docker availability.
2. Reads local Ollama model names when the local API is reachable.
3. Loads the trial image.
4. Replaces only the named `grc-simple` trial container.
5. Selects a free loopback port.
6. Starts the hardened container with the persistent `grc_data` volume.
7. Waits up to 90 seconds for application health.
8. Opens the browser after the application is ready.

## 4. Start on Linux

```bash
./run-linux.sh ./grc-simple-trial-1.3.2.tar.gz
```

If host Ollama is required, configure it so containers can reach the approved host endpoint. Binding Ollama only to host loopback may prevent Docker containers from connecting on Linux.

## 5. Environment options

| Variable | Example | Purpose |
|---|---|---|
| `TRIAL_HTTP_PORT` | `8080` | Preferred loopback host port |
| `TRIAL_CONTAINER` | `ai-grc-trial` | Container name |
| `TRIAL_STUB_AI` | `1` or `0` | Rules-only or live endpoint mode |
| `TRIAL_LLM_BASE_URL` | `http://host.docker.internal:11434/v1` | Ollama-compatible API |
| `TRIAL_LLM_MODEL` | `GRC2-4b:latest` | Approved model name and tag |

## Troubleshooting

### Double-clicking the BAT file appears to do nothing

Use the included `run-windows.bat`, not an older copied launcher. It prints a start banner and pauses before closing on success or failure. If Windows policy blocks scripts, open PowerShell in the extracted folder and run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\run-windows.ps1
```

### Docker is installed but unavailable

Start Docker Desktop and wait until `docker info` succeeds. On Windows, Docker Desktop may use WSL 2 and the `vmmemWSL` process while it is running. To stop those resources after evaluation, stop the trial container and quit Docker Desktop normally.

### Port 8000 is busy

The Windows launcher scans nearby ports automatically. On Linux, choose a port before launch:

```bash
TRIAL_HTTP_PORT=8080 ./run-linux.sh ./grc-simple-trial-1.3.2.tar.gz
```

### The UI starts but AI is unavailable

This is expected in rules-only mode. Confirm Ollama is running, the model is installed, and the endpoint is reachable from Docker. The release does not pull models automatically.

### The container starts but never becomes healthy

```text
docker ps -a --filter name=grc-simple
docker logs --tail 80 grc-simple
```

Redact evaluation content before sharing logs.

### Stop all trial activity

```text
docker stop grc-simple
```

Stopping the container does not delete the image or volume. On Windows, quit Docker Desktop normally if WSL 2 resources should also stop.
