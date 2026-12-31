# binutils-riscv
Latest GNU buildutils releases for RISC-V architecture from official upstream


This repository is set up to trigger CI for periodic release. There is no change to the source code. The CI file just fetches the source code from upstream repository and builds it

## Installation

```bash
wget https://github.com/Cloud-V-10xE/RISC-V-software/releases/latest/download/binutils-<version>-riscv64-linux.tar.gz
sudo tar -xzf binutils-<version>-riscv64-linux.tar.gz -C /usr/local/ --no-same-owner
```

`/usr/local/bin` precedes the system directories in the default `PATH`, so these programs
take precedence over those of the system for every user.

This release is set up as part of RISC-V software releases provided by [Cloud-V](https://cloud-v.co).

If you have a package which you would like us to add, contact us at https://cloud-v.co/contactus or join our [Discord server](https://discord.gg/H7EGrzV93p) :)
