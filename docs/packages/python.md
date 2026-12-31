# Python 3.13

Python 3.13 is a stable release series of the Python programming language, featuring significant performance improvements from the "faster CPython" project.

## Why prebuilt for RISC-V?

`apt install python3` on Ubuntu Noble gives Python 3.12. Python 3.13 introduces a free-threaded mode (no GIL), a new REPL, improved error messages, and up to 60% speedup on some workloads. No official prebuilt riscv64 binary exists for 3.13.

## Installation

```bash
sudo apt-get install libffi8 libgdbm6t64 libncursesw6 libreadline8t64 libsqlite3-0 libtk8.6
wget https://github.com/Cloud-V-10xE/RISC-V-software/releases/latest/download/python-<version>-riscv64-linux.tar.gz
sudo tar -xzf python-<version>-riscv64-linux.tar.gz -C /usr/local/ --no-same-owner
```

The first command installs the runtime libraries on Ubuntu 24.04, where the package is built.
Without them, Python starts, but modules such as `sqlite3` and `ctypes` cannot be imported.

`/usr/local/bin` precedes `/usr/bin` in the default `PATH`, so `python3` and `pip3` then refer
to Python 3.13 as well. Ubuntu's own tools continue to use `/usr/bin/python3`.

## Usage

```bash
python3.13 --version
python3.13 -m venv ~/py313
~/py313/bin/pip install requests
```

Some packages with C extensions, such as NumPy, provide no riscv64 wheels on PyPI. `pip` then
builds them from source, which requires at least a compiler (`sudo apt-get install build-essential`).

## License

PSF-2.0 — https://docs.python.org/3/license.html
