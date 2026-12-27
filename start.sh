#!/usr/bin/env bash
set -euo pipefail

PORT="${PORT:-8080}"
URL="http://localhost:${PORT}"

# 1. Verify Java >= 21
if ! command -v java >/dev/null 2>&1; then
  echo "Error: Java 21+ is required but not installed."
  echo "Install it via:"
  echo "  macOS:  brew install openjdk@21"
  echo "  Ubuntu: sudo apt update && sudo apt install -y openjdk-21-jdk"
  exit 1
fi

JAVA_MAJOR=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}' | cut -d. -f1)
if [ "${JAVA_MAJOR:-0}" -lt 21 ]; then
  echo "Error: Java 21+ is required (detected Java ${JAVA_MAJOR})."
  exit 1
fi

# 2. Check FFmpeg (optional — app runs safely in degraded mode without it)
if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "Warning: ffmpeg not found. Local keyframe extraction will use safe fallback counts."
  echo "  Install optional ffmpeg via: brew install ffmpeg  OR  sudo apt install -y ffmpeg"
fi

# 3. Check optional Phonon TTS sidecar (http://localhost:8880)
PHONON_URL="${PHONON_BASE_URL:-http://localhost:8880}"
if command -v curl >/dev/null 2>&1 && curl -fsS --max-time 1 "${PHONON_URL}/health" >/dev/null 2>&1; then
  echo "Phonon TTS sidecar detected at ${PHONON_URL} (\$0.00 / Local TTS)."
else
  echo "Info: Phonon sidecar not running at ${PHONON_URL}. Using browser WASM / speechSynthesis fallback."
  echo "  Tip: Run 'docker compose up --build' for full catalog voices (phonon-31m-en q8)."
fi

# 4. Check port availability
if command -v lsof >/dev/null 2>&1 && lsof -i :"${PORT}" >/dev/null 2>&1; then
  echo "Error: Port ${PORT} is already in use. Free it or run with PORT=8081 ./start.sh"
  exit 1
fi

# 4. Launch app & open browser if GUI exists
chmod +x ./mvnw
echo "Starting Knowledge Consolidation Engine at ${URL} ..."
(
  sleep 4
  if [ -n "${DISPLAY:-}" ] || [ "$(uname)" = "Darwin" ]; then
    if command -v open >/dev/null 2>&1; then open "${URL}" >/dev/null 2>&1 || true
    elif command -v xdg-open >/dev/null 2>&1; then xdg-open "${URL}" >/dev/null 2>&1 || true
    fi
  fi
) &

exec env MAVEN_OPTS="-Djava.awt.headless=true" ./mvnw spring-boot:run -Dspring-boot.run.jvmArguments="-Djava.awt.headless=true"
