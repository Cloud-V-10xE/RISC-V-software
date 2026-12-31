# ONNX Runtime

ONNX Runtime is Microsoft's cross-platform ML inference engine, supporting models from PyTorch, TensorFlow, scikit-learn, and more via the ONNX format.

## Why prebuilt for RISC-V?

No riscv64 wheel exists on PyPI for onnxruntime. It is widely used for deploying quantized models efficiently — important for resource-constrained RISC-V deployments. This prebuilt wheel enables ONNX model inference without a multi-hour build from source.

## Installation

The wheel targets Python 3.12, the version shipped with Ubuntu 24.04. Ubuntu permits `pip install` only inside a virtual environment:

```bash
sudo apt-get install python3-venv python3-numpy
/usr/bin/python3 -m venv --system-site-packages ~/ml
~/ml/bin/pip install --upgrade pip
wget https://github.com/Cloud-V-10xE/RISC-V-software/releases/latest/download/onnxruntime-<version>-riscv64-linux.tar.gz
mkdir onnxruntime
tar -xzf onnxruntime-<version>-riscv64-linux.tar.gz -C onnxruntime
~/ml/bin/pip install onnxruntime/onnxruntime-*.whl
```

Run your programs with `~/ml/bin/python`.

For C and C++, the archive also contains the library in `lib/` and the header files in `include/`.

## Usage

```python
import onnxruntime as ort
session = ort.InferenceSession("model.onnx")
outputs = session.run(None, {"input": input_data})
```

## License

MIT — https://github.com/microsoft/onnxruntime/blob/main/LICENSE
