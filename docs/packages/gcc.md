# GCC — GNU Compiler Collection

GCC is the standard compiler for Linux systems, supporting C, C++, Fortran, Go, and more.

## Why prebuilt for RISC-V?

`apt install gcc` on Ubuntu Noble gives you GCC 13. GCC 14 and 15 include significant RISC-V specific optimizations — better vectorization using the V extension, improved code generation for the RVA22 profile, and new intrinsics. Developers targeting modern RISC-V hardware need these newer versions but cannot get them from package managers.

## Installation

```bash
sudo apt-get install binutils libc6-dev libgmp10 libmpc3 libmpfr6
wget https://github.com/Cloud-V-10xE/RISC-V-software/releases/latest/download/gcc-<version>-riscv64-linux.tar.gz
sudo tar -xzf gcc-<version>-riscv64-linux.tar.gz -C /usr/local/ --no-same-owner
```

C++ programs built with this compiler use its newer `libstdc++`. Run `sudo ldconfig` once so
that the dynamic linker finds it in `/usr/local/lib`.

## Usage

```bash
gcc --version
g++ --version
gfortran --version
```

## License

GPL-3.0 — https://gcc.gnu.org/onlinedocs/gcc/Copying.html
