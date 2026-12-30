#!/usr/bin/env bash
# Build opencti/worker:<TAG>-patched from the current fork working tree.
# Run ON the docker host that already has opencti/worker:<TAG> (QM150).
set -euo pipefail

TAG="${OPENCTI_TAG:-7.261224.0}"
IMAGE="opencti/worker:${TAG}-patched"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

SRC_PYWORK="$ROOT/client-python/pycti/api/opencti_api_work.py"
SRC_WORKER="$ROOT/opencti-worker/src/worker.py"

[ -f "$SRC_PYWORK" ] || { echo "MISSING $SRC_PYWORK"; exit 1; }
[ -f "$SRC_WORKER" ] || { echo "MISSING $SRC_WORKER (confirm worker src path with: git grep -n 'push_queue = connector_config')"; exit 1; }
docker image inspect "opencti/worker:${TAG}" >/dev/null 2>&1 \
  || { echo "base image opencti/worker:${TAG} absent on this host"; exit 1; }

CTX="$(mktemp -d)"; trap 'rm -rf "$CTX"' EXIT
mkdir -p "$CTX/pycti/api" "$CTX/worker"
cp "$SRC_PYWORK" "$CTX/pycti/api/opencti_api_work.py"
cp "$SRC_WORKER" "$CTX/worker/worker.py"
cp "$ROOT/deploy/worker-overlay/Dockerfile" "$CTX/Dockerfile"

docker build --build-arg "BASE_IMAGE=opencti/worker:${TAG}" -t "$IMAGE" "$CTX"

# Syntax-check the patched modules inside the image (compile() writes no .pyc).
docker run --rm --entrypoint python "$IMAGE" -c \
 "import pathlib;[compile(pathlib.Path(p).read_text(),p,'exec') for p in ['/usr/local/lib/python3.12/site-packages/pycti/api/opencti_api_work.py','/opt/opencti-worker/worker.py']];print('patched syntax OK')"

echo "BUILT $IMAGE"
