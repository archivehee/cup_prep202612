#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
ENV_NAME="${WSDM_ENV:-wsdm2027}"
command -v conda >/dev/null || { echo "Conda is required" >&2; exit 1; }
if ! conda run -n "$ENV_NAME" python -c 'import sys; assert sys.version_info[:2] == (3,11)' >/dev/null 2>&1; then
  if conda run -n "$ENV_NAME" python --version >/dev/null 2>&1; then
    echo "Existing $ENV_NAME has wrong Python version; choose another WSDM_ENV." >&2
    exit 1
  fi
  conda create -n "$ENV_NAME" python=3.11 pip -y
fi
conda run --no-capture-output -n "$ENV_NAME" python -m pip install --upgrade pip
conda run --no-capture-output -n "$ENV_NAME" python -m pip install torch==2.8.0 --index-url https://download.pytorch.org/whl/cu128
conda run --no-capture-output -n "$ENV_NAME" python -m pip install -r requirements.txt
conda run -n "$ENV_NAME" python -m pip check
conda run -n "$ENV_NAME" python -m pip freeze > installed.local.txt
conda run -n "$ENV_NAME" python -m ipykernel install --user --name "$ENV_NAME" --display-name "Python ($ENV_NAME)"
