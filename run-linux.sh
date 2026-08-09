#!/usr/bin/env bash
# GRC Simple trial - load and start (Linux / macOS).
# Usage: bash run-linux.sh [file.tar.gz]
set -euo pipefail

FILE="${1:-grc-simple-trial-1.3.2.tar.gz}"
CONTAINER="${TRIAL_CONTAINER:-grc-simple}"
HOST_PORT="${TRIAL_HTTP_PORT:-8000}"
BASE_URL="${TRIAL_LLM_BASE_URL:-http://host.docker.internal:11434/v1}"
MODEL="${TRIAL_LLM_MODEL:-}"
STUB_AI="${TRIAL_STUB_AI:-}"

if [ ! -f "$FILE" ]; then
  echo "File '$FILE' not found."
  echo "Usage: bash run-linux.sh grc-simple-trial-1.3.2.tar.gz"
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is not installed or not on PATH. Install it first:"
  echo "  https://docs.docker.com/engine/install/"
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "Docker is installed, but the Docker daemon is not running."
  exit 1
fi

if ! [[ "$HOST_PORT" =~ ^[0-9]+$ ]] || [ "$HOST_PORT" -lt 1 ] || [ "$HOST_PORT" -gt 65535 ]; then
  echo "TRIAL_HTTP_PORT must be a number between 1 and 65535."
  exit 1
fi

echo "Loading image from $FILE ..."
docker load --input "$FILE"

# Probe Ollama from the same Docker boundary used by the application. This
# avoids claiming local-model mode when a Linux Ollama service only listens on
# host loopback and is therefore unreachable from containers.
OLLAMA_TAGS=""
if [ "$BASE_URL" = "http://host.docker.internal:11434/v1" ]; then
  OLLAMA_TAGS="$(docker run --rm \
    --add-host=host.docker.internal:host-gateway \
    --entrypoint python grc-simple-trial:1.3.2 \
    -c "import urllib.request; print(urllib.request.urlopen('http://host.docker.internal:11434/api/tags', timeout=3).read().decode())" \
    2>/dev/null || true)"
fi

if [ -z "$MODEL" ]; then
  if printf '%s' "$OLLAMA_TAGS" | grep -Fq '"name":"GRC2-4b:latest"'; then
    MODEL="GRC2-4b:latest"
  else
    MODEL="$(printf '%s' "$OLLAMA_TAGS" | grep -o '"name":"[^"]*"' | head -1 | cut -d'"' -f4 || true)"
    MODEL="${MODEL:-GRC2-4b:latest}"
  fi
fi

if [ -z "$STUB_AI" ]; then
  if [ "${TRIAL_LLM_BASE_URL:-}" != "" ] || \
     printf '%s' "$OLLAMA_TAGS" | grep -Fq "\"name\":\"$MODEL\""; then
    STUB_AI=0
  else
    STUB_AI=1
  fi
fi

if [ "$STUB_AI" = "0" ]; then
  echo "Starting with model endpoint: $BASE_URL"
  echo "Model: $MODEL"
else
  echo "Starting in rules-only mode. Local models can be configured in the UI."
fi

docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

echo "Starting GRC Simple ..."
if ! STARTED="$(docker run -d --name "$CONTAINER" \
  --init \
  --add-host=host.docker.internal:host-gateway \
  -p "127.0.0.1:${HOST_PORT}:8000" \
  -v grc_data:/data \
  --read-only \
  --tmpfs=/tmp:rw,noexec,nosuid,size=64m \
  --cap-drop=ALL \
  --security-opt=no-new-privileges:true \
  --pids-limit=256 \
  -e "STUB_AI=$STUB_AI" \
  -e LLM_PROVIDER=ollama \
  -e "LLM_BASE_URL=$BASE_URL" \
  -e "LLM_MODEL=$MODEL" \
  -e "OLLAMA_BASE_URL=$BASE_URL" \
  -e "OLLAMA_MODEL=$MODEL" \
  grc-simple-trial:1.3.2 2>&1)"; then
  echo "Docker could not start the trial container:"
  echo "$STARTED"
  exit 1
fi

echo "Waiting for the application to become ready ..."
READY=0
for _ in $(seq 1 90); do
  STATE="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$CONTAINER" 2>/dev/null || true)"
  if [ "$STATE" = "healthy" ]; then
    READY=1
    break
  fi
  if [ "$STATE" = "exited" ] || [ "$STATE" = "dead" ]; then
    break
  fi
  sleep 1
done

if [ "$READY" != "1" ]; then
  echo "The application did not become healthy. Recent logs:"
  docker logs --tail 80 "$CONTAINER" 2>&1 || true
  exit 1
fi

URL="http://localhost:$HOST_PORT"
echo ""
echo "Started container: $STARTED"
echo "Open:             $URL"
echo "Stop with:        docker stop $CONTAINER"
echo "Start again with: docker start $CONTAINER"
echo "Logs:             docker logs $CONTAINER"

if command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$URL" >/dev/null 2>&1 || true
elif command -v open >/dev/null 2>&1; then
  open "$URL" >/dev/null 2>&1 || true
fi
