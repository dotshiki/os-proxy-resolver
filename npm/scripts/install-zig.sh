#!/usr/bin/env bash

# Installs zig and cargo-zigbuild so the Node addon can be cross-compiled with
# a pinned glibc floor (2.28, the floor VS Code itself supports).
#
# The zig tarballs are statically linked, so they run on any glibc. The
# prebuilt cargo-zigbuild binaries need a newer glibc than some of the runners
# we build on, so it is installed from source.

set -euo pipefail

ZIG_VERSION=0.17.1
CARGO_ZIGBUILD_VERSION=0.25.0

uname_arch=$(uname -m)
case "$uname_arch" in
	x86_64)
		zig_arch=x86_64
		zig_sha256=3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a
		;;
	aarch64 | arm64)
		zig_arch=aarch64
		zig_sha256=a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795
		;;
	*)
		echo "Unsupported architecture ${uname_arch}" >&2
		exit 1
		;;
esac

if ! command -v zig > /dev/null 2>&1; then
	zig_file="zig-${zig_arch}-linux-${ZIG_VERSION}.tar.xz"
	mkdir -p "$HOME/zig"
	curl --retry 12 --retry-delay 30 -sSL "https://ziglang.org/download/${ZIG_VERSION}/${zig_file}" \
		| tar xJ --strip-components=1 -C "$HOME/zig"
	echo "${zig_sha256}  $HOME/zig/zig" | sha256sum -c - > /dev/null
	echo "$HOME/zig" >> "$GITHUB_PATH"
	export PATH="$HOME/zig:$PATH"
fi
zig version

if ! command -v cargo-zigbuild > /dev/null 2>&1; then
	CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$HOME/.cargo/cargo-zigbuild-target}" \
		cargo install --locked cargo-zigbuild --version "${CARGO_ZIGBUILD_VERSION}"
fi
cargo zigbuild --help > /dev/null
