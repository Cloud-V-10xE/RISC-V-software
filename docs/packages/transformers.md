# Hugging Face Transformers

The Transformers library provides thousands of pretrained models for NLP, vision, and audio tasks. The standard library for modern ML inference.

## Why prebuilt for RISC-V?

Transformers itself is pure Python. Its dependencies `tokenizers` and `safetensors` contain Rust code and have provided riscv64 wheels on PyPI since 2026. This wheel is built monthly on RISC-V hardware and installed there together with them, which confirms that the version loads on riscv64.

## Installation

NumPy and PyYAML provide no riscv64 wheels on PyPI, so install them from Ubuntu. Ubuntu 24.04 permits `pip install` only inside a virtual environment:

```bash
sudo apt-get install python3-venv python3-numpy python3-yaml
/usr/bin/python3 -m venv --system-site-packages ~/ml
~/ml/bin/pip install --upgrade pip
wget https://github.com/Cloud-V-10xE/RISC-V-software/releases/latest/download/transformers-<version>-py3-none-linux_riscv64.whl
~/ml/bin/pip install transformers-<version>-py3-none-linux_riscv64.whl
```

Transformers 5.25 and later also require the package `kernels`. It provides no riscv64 wheel on PyPI yet, so `pip` builds it from source, which requires a compiler (`sudo apt-get install build-essential`) and [Rust](https://rustup.rs).

Running models also requires [PyTorch](pytorch.md) in the same environment. Run your programs with `~/ml/bin/python`.

## Usage

```python
from transformers import pipeline
classifier = pipeline("sentiment-analysis")
result = classifier("RISC-V is the future of open hardware")
print(result)
```

## License

Apache-2.0 — https://github.com/huggingface/transformers/blob/main/LICENSE
