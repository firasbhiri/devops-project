#!/usr/bin/env bash
# Usage: matrix.sh <phase: build|run|smoke> <node_version> <image> <port> [app_version]
# Une phase = un stage Jenkins, exécutée en parallèle pour chaque version de Node.
set -u
PHASE="$1"; NODE_V="$2"; IMAGE="$3"; PORT="$4"; APP_V="${5:-dev}"
OUT=artifacts/node-$NODE_V; mkdir -p "$OUT"
CNAME="app-node$NODE_V-${BUILD_TAG:-local}"; CNAME=${CNAME//[^a-zA-Z0-9_.-]/_}

case "$PHASE" in
  build)
    echo "=== [Node $NODE_V] BUILD ===" | tee "$OUT/build.log"
    if docker build --build-arg NODE_VERSION="$NODE_V" --build-arg APP_VERSION="$APP_V" \
         -t "$IMAGE:node$NODE_V" . >> "$OUT/build.log" 2>&1; then
      echo "BUILD: PASSED" > "$OUT/status.txt"
    else
      echo "BUILD: FAILED" > "$OUT/status.txt"; tail -n 20 "$OUT/build.log"; exit 1
    fi ;;
  run)
    echo "=== [Node $NODE_V] RUN ===" | tee -a "$OUT/build.log"
    docker rm -f "$CNAME" >/dev/null 2>&1 || true
    if docker run -d --name "$CNAME" -p "$PORT:3000" \
         -e BREAK_HEALTH="${BREAK_HEALTH:-false}" "$IMAGE:node$NODE_V" >> "$OUT/build.log" 2>&1; then
      echo "RUN: PASSED" >> "$OUT/status.txt"
    else
      echo "RUN: FAILED" >> "$OUT/status.txt"; exit 1
    fi ;;
  smoke)
    echo "=== [Node $NODE_V] SMOKE ===" | tee -a "$OUT/build.log"
    RC=0
    bash scripts/smoke.sh "http://${SMOKE_HOST:-localhost}:$PORT" "$OUT/smoke-result.txt" || RC=1
    docker logs "$CNAME" > "$OUT/container.log" 2>&1 || true
    if [ $RC -eq 0 ]; then echo "SMOKE: PASSED" >> "$OUT/status.txt"
    else echo "SMOKE: FAILED" >> "$OUT/status.txt"; fi
    exit $RC ;;
  cleanup)
    docker rm -f "$CNAME" >/dev/null 2>&1 || true ;;
  *) echo "phase inconnue: $PHASE"; exit 2 ;;
esac
