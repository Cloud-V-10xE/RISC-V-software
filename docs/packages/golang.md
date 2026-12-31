# Go — Programming Language Toolchain

Go is a statically typed, compiled language designed for simplicity and concurrency. Used by Docker, Kubernetes, Terraform, and much of the cloud-native ecosystem.

## Why prebuilt for RISC-V?

This is no longer necessary: the Go project has published riscv64 builds on go.dev/dl since Go 1.21, and this repository no longer builds Go.

## Installation

```bash
wget https://go.dev/dl/go<version>.linux-riscv64.tar.gz
sudo rm -rf /usr/local/go
sudo tar -xzf go<version>.linux-riscv64.tar.gz -C /usr/local/ --no-same-owner
export PATH=/usr/local/go/bin:$PATH
```

## Usage

```bash
go version
go build ./...
go test ./...
```

## License

BSD-3-Clause — https://github.com/golang/go/blob/master/LICENSE
