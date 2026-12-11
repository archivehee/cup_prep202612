#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"
export CUDA_DEVICE_ORDER=PCI_BUS_ID
export CUDA_VISIBLE_DEVICES="${CUDA_VISIBLE_DEVICES:-2}"
ENV_NAME="${WSDM_ENV:-wsdm2027}"
PY=(conda run --no-capture-output -n "$ENV_NAME" python)
KIT="$ROOT/upstream/starter-kit"
cmd="${1:-help}"
if [[ $# -gt 0 ]]; then shift; fi
case "$cmd" in
 setup) bash scripts/setup.sh ;;
 upstream) bash scripts/upstream.sh ;;
 download) "${PY[@]}" scripts/download.py "$@" ;;
 gpu) "${PY[@]}" scripts/gpu.py ;;
 eda) "${PY[@]}" -m jupyterlab --no-browser --ip=127.0.0.1 "$@" ;;
 build) cd "$KIT"; "${PY[@]}" docker/launch.py build "$@" ;;
 check) cd "$KIT"; "${PY[@]}" docker/launch.py check --data "$ROOT/data/extracted/data" --resources "$ROOT/data/extracted/resources" "$@" ;;
 baseline|method)
   dataset="${1:?dataset required}"; shift
   if [[ "$cmd" == baseline ]]; then
     baseline="${1:?baseline required}"; shift
     case "$baseline" in bm25|dense_static|random|no_retrieval) ;; *) exit 2;; esac
     method="algorithms/baselines/$baseline.py"
     image="agentic-algorithm:cpu"
   else
     cp -a "$ROOT/algorithms/." "$KIT/algorithms/"
     method="algorithms/methods/research.py"
     image="cup-research:cpu"
     (cd "$KIT"; docker build --platform linux/amd64 -f docker/Dockerfile.algorithm -t "$image" .)
   fi
   cd "$KIT"
   "${PY[@]}" docker/launch.py run --dataset "$dataset" --method "$method" --algorithm-image "$image" --config "$ROOT/configs/local.yaml" --data "$ROOT/data/extracted/data" --resources "$ROOT/data/extracted/resources" "$@"
   ;;
 help) echo 'Usage: ./run.sh {setup|upstream|download|gpu|eda|build|check|baseline DATASET NAME|method DATASET} [flags]' ;;
 *) echo "Unknown command: $cmd" >&2; exit 2 ;;
esac
