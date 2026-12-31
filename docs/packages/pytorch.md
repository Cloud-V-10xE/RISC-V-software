# PyTorch

PyTorch is an open-source machine learning framework by Meta, widely used for deep learning research and production deployment.

## Why prebuilt for RISC-V?

PyPI does not distribute riscv64 wheels for PyTorch. Building from source requires Bazel, hours of compilation, and careful dependency management. This prebuilt wheel enables ML workloads and inference on RISC-V hardware without that barrier.

## Installation

The wheel targets Python 3.12, the version shipped with Ubuntu 24.04. Ubuntu permits `pip install` only inside a virtual environment:

```bash
sudo apt-get install python3-venv python3-numpy libopenblas0 libgomp1
/usr/bin/python3 -m venv --system-site-packages ~/ml
~/ml/bin/pip install --upgrade pip
wget https://github.com/Cloud-V-10xE/RISC-V-software/releases/latest/download/torch-<version>-cp312-cp312-linux_riscv64.whl
~/ml/bin/pip install torch-<version>-cp312-cp312-linux_riscv64.whl
```

Run your programs with `~/ml/bin/python`.

## Usage

```python
import torch
print(torch.__version__)
x = torch.rand(3, 3)
print(x)
```

## License

BSD-3-Clause — https://github.com/pytorch/pytorch/blob/main/LICENSE
