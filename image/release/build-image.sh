#!/bin/bash
# SPDX-License-Identifier: MIT
# Makes the public boot image from a linux-gemini package. As root, for card/build-packages.sh.
# usage: image/release/build-image.sh LINUX_GEMINI_PACKAGE WORKDIR OUTPUT_DIR
# WORKDIR/boot2/boot2-padded.img is the image. Its record goes to OUTPUT_DIR/station.json, and the
# sources of BusyBox to OUTPUT_DIR/sources.
set -euo pipefail
[ "$#" -eq 3 ] && [ -f "$1" ] || { sed -n '4p' "$0" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
package=$(realpath "$1")
mkdir -p "$2" "$3"
work=$(cd "$2" && pwd) out=$(cd "$3" && pwd)
rm -rf --one-file-system "$work/linux" "$work/boot2"
mkdir "$work/linux"
bsdtar -xf "$package" -C "$work/linux"
"$here/build-parent.sh" "$work/parent"
python3 "$here/../compose-station.py" --public "$work/linux/usr/lib/gemini/linux" \
	"$work/parent/out/parent-initramfs.img" "$work/parent/out/tools" "$work/boot2"
cp "$work/boot2/station.json" "$out/station.json"
cp "$work/parent/out/packages.txt" "$out/image-packages.txt"
"$here/sources.sh" "$work/parent" "$out/sources"
