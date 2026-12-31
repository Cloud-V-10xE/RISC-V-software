# Ruby

Ruby is a dynamic, object-oriented programming language designed for developer happiness. Powers Rails, Jekyll, and many other frameworks.

## Why prebuilt for RISC-V?

`apt install ruby` on Ubuntu Noble gives Ruby 3.2. Newer versions bring better memory management and new language features. YJIT, the just-in-time compiler of Ruby, does not support riscv64 yet. No prebuilt riscv64 binary exists for these versions.

## Installation

```bash
sudo apt-get install libffi8 libgmp10 libyaml-0-2
wget https://github.com/Cloud-V-10xE/RISC-V-software/releases/latest/download/ruby-<version>-riscv64-linux.tar.gz
sudo tar -xzf ruby-<version>-riscv64-linux.tar.gz -C /usr/local/ --no-same-owner
```

The first command installs the runtime libraries on Ubuntu 24.04, where the package is built.

## Gems

RubyGems, Bundler and the bundled gems (rake, minitest, rbs and others) are included. To install further gems:

```bash
sudo gem install <name>
```

Gems with C extensions also require a compiler: `sudo apt-get install build-essential`.

## License

Ruby License / BSD-2-Clause — https://www.ruby-lang.org/en/about/license.txt
