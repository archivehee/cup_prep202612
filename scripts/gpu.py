import os
import torch
print("CUDA_VISIBLE_DEVICES:", os.environ.get("CUDA_VISIBLE_DEVICES"))
print("torch:", torch.__version__, "CUDA:", torch.version.cuda)
if not torch.cuda.is_available():
    raise SystemExit("CUDA unavailable")
print(torch.cuda.get_device_name(0), torch.cuda.get_device_capability(0))
x = torch.ones(16, device="cuda:0")
assert x.sum().item() == 16
print("CUDA smoke test passed")
