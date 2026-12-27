# PyTextOS Source Building

This README provides the specification to build PyTextOS.

## Requirements
- Alpine 3.24
- Linux kernel 6.18.67
- QEMU on Windows
- Build packages

To install all build packages, run `apk add build-base bc bison flex elfutils-dev openssl-dev perl python3 grub grub-bios xorriso mtools syslinux micropython patchelf e2fsprogs cpio gzip xz curl tar linux-headers ncurses-dev`

---

Download the source file named 'sysrey-source' and put it in your C drive. Run `build.sh` to compile and build PyTextOS. ALl source code is inside `build.sh`
