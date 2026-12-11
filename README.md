# WSDM Cup 2027 — Agentic Search

Solo research workspace. [Competition](https://wsdm2027-cup.github.io/agenticsearch/) | [Dataset](https://huggingface.co/datasets/agentic-search-review-team/agentic-search) | [Starter Kit](https://github.com/wsdm2027-cup/wsdm2027-cup.github.io/tree/main/starter-kit)

## Quick start (Linux)
Requires Conda, git, unzip, Docker Engine and Compose v2. Allow at least 30 GB plus Docker/model storage. Check shared GPU availability first.

```bash
git clone https://github.com/archivehee/cup_prep202612.git
cd cup_prep202612
./run.sh setup
./run.sh gpu
./run.sh upstream
conda activate wsdm2027
hf auth login
./run.sh download
./run.sh eda
```

Accept dataset access terms on Hugging Face first. Never commit tokens. EDA opens locally on port 8888; from your laptop use SSH port forwarding (ssh -L 8888:localhost:8888 USER@SERVER). Open EDA/01_overview.ipynb and choose Python (wsdm2027).

The setup command creates a named Conda environment with Python 3.11 and installs PyTorch CUDA 12.8 and research dependencies. No system Python or base environment changes are needed. All run.sh Python commands use conda run, so activation is optional except for direct commands such as hf auth login. Set WSDM_ENV consistently to use a different environment name. Re-running setup reuses an existing Python 3.11 environment. The local pip freeze is saved to installed.local.txt.

## Official baseline
```bash
./run.sh build
./run.sh check
cp upstream/starter-kit/config.yaml configs/local.yaml
# Edit model.base_url and model.name in configs/local.yaml
# Use Qwen3.5-9B, OpenAI-compatible API, thinking disabled.
read -rsp 'Model API key: ' MODEL_API_KEY; echo
export MODEL_API_KEY
./run.sh baseline alfworld bm25 --smoke 2
./run.sh baseline all dense_static
```

GPU 2 is reserved only by convention, not locked; inspect nvidia-smi before running. CUDA_VISIBLE_DEVICES defaults to 2; override explicitly if needed. The official Docker evaluation runs on CPU. A local GPU model server is optional and not installed by this scaffold; use a reachable compatible endpoint (container localhost is not the host). See upstream README/config for provider-specific settings.

## Custom method
Edit algorithms/methods/research.py. Copy additional modules under algorithms/ and add dependencies in upstream/starter-kit/docker/requirements.algorithm.txt (track custom dependency changes separately before submission).
```bash
./run.sh method hotpotqa --smoke 2
```
The method command copies the tracked research overlay, rebuilds the CPU image and executes the official launcher. The sample method returns generic guidance, not a competitive model. Results are in upstream/starter-kit/results/. Record commit, model configuration, seed if supported, dataset and metrics in experiments/README.md.

## Layout
- run.sh: unified commands
- scripts/: environment, data, diagnostics
- EDA/: notebook (schema, lengths, counts)
- algorithms/: research overlay
- configs/: local model configuration (ignored)
- upstream/: pinned official code (ignored)
- data/: downloaded archive and extracted resources (ignored)
- experiments/: tracked research notes

Official scores: mean of ALFWorld success, WebShop reward and HotpotQA exact match. Limits: 300 s, 50 actions, 50 calls. Official submission runs offline on CPU; preserve official interfaces. Do not upload benchmark data, keys, or generated outputs. See upstream README for exact five-item submission archive. This repository is public; consider making it private for competitive work.

## Reproducibility
Starter kit is pinned in scripts/upstream.sh. Python direct dependencies are pinned; transitive versions are not fully locked. After setup save pip freeze locally. No end-to-end server test has been performed.
