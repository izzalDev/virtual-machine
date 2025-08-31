#!/usr/bin/env bash

case $(arch) in
x86_64)
	qemu_bin="qemu-system-x86_64"
	image_url="https://dl-cdn.alpinelinux.org/alpine/v3.22/releases/cloud/generic_alpine-3.22.1-x86_64-bios-cloudinit-r0.qcow2"
	;;
aarch64)
	qemu_bin="qemu-sytem-aarch64"
	image_url="https://cloud.debian.org/images/cloud/trixie/latest/debian-13-nocloud-arm64.qcow2"
	;;
*)
	echo "Unsupported architecture: $(arch)"
	exit 1
	;;
esac

image_path=cache/$(basename $image_url)

if ! command -v "$qemu_bin" >/dev/null 2>&1; then
	echo "Required QEMU binary not found or not in path: $qemu_bin"
	exit 1
fi

if ! qemu-img --version >/dev/nul 2>&1; then
	echo "Required QEMU binary not found or not in path: qemu-img"
	exit 1
fi

echo "Found: $qemu_bin"

mkdir -p cache
if [ ! -f $image_path ]; then
	wget -P cache $image_url
fi

qemu-system-x86_64 \
	-m 2048 \
	-smp 3 \
	-net nic \
	-net user \
	-drive file=$image_path,format=qcow2 \
	-smbios type=1,serial=ds='nocloud;s=http://10.0.2.2:8000/' \
	-device virtio-rng-pci \
	-nographic
