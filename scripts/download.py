"""Fetch gated official archive using local HF credentials; verify before extraction."""
from pathlib import Path
import hashlib
import shutil
import zipfile
from huggingface_hub import hf_hub_download

root = Path(__file__).resolve().parents[1] / "data"
root.mkdir(exist_ok=True)
repo = "agentic-search-review-team/agentic-search"
def fetch(name):
    return Path(hf_hub_download(repo, filename=name, repo_type="dataset", local_dir=root))
checks = fetch("SHA256SUMS")
archive = fetch("data-resources.zip")
expected = next(line.split()[0] for line in checks.read_text().splitlines()
                if line.split() and line.split()[-1].lstrip("*").endswith(archive.name))
with archive.open("rb") as f:
    actual = hashlib.file_digest(f, "sha256").hexdigest()
if actual.lower() != expected.lower():
    raise RuntimeError("SHA256 mismatch")
dest = root / "extracted"
if (dest / ".verified").exists() and (dest / ".verified").read_text() == actual:
    print("Already extracted:", dest)
    raise SystemExit(0)
if dest.exists():
    raise RuntimeError("Existing incomplete extraction: inspect and rename data/extracted first")
with zipfile.ZipFile(archive) as z:
    required = sum(i.file_size for i in z.infolist())
    if shutil.disk_usage(root).free < required:
        raise RuntimeError("Insufficient disk space")
    dest.mkdir()
    for item in z.infolist():
        target = (dest / item.filename).resolve()
        if not target.is_relative_to(dest.resolve()):
            raise RuntimeError("Unsafe archive path")
    z.extractall(dest)
if not (dest / "data").is_dir() or not (dest / "resources").is_dir():
    candidates = [p for p in dest.iterdir() if p.is_dir() and (p / "data").is_dir() and (p / "resources").is_dir()]
    if len(candidates) != 1:
        raise RuntimeError("Inspect extracted archive layout")
    for name in ("data", "resources"):
        shutil.move(str(candidates[0] / name), dest / name)
for domain in ("alfworld", "webshop", "hotpotqa"):
    for name in ("tasks.jsonl", "trajectories.jsonl"):
        if not (dest / "data" / domain / name).is_file():
            raise RuntimeError(f"Missing {domain}/{name}")
(dest / ".verified").write_text(actual)
print("Verified and extracted:", dest)
