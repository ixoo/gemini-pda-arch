#!/bin/bash
# SPDX-License-Identifier: MIT
# Collects the sources of what is in the public boot image and no recipe carries: Linux, the
# repository that patches and builds it, and BusyBox with Alpine's recipe.
# usage: image/release/sources.sh KERNEL_REPOSITORY PARENT_WORKDIR OUTPUT_DIR
#   KERNEL_REPOSITORY  a clean clone of gemini-pda-linux, at the commit that was built
#   PARENT_WORKDIR     build-parent.sh's, for the BusyBox that it took from Alpine
set -euo pipefail
[ "$#" -eq 3 ] || { sed -n '5,7p' "$0" >&2; exit 2; }
mkdir -p "$3"
kernel=$(cd "$1" && pwd) apk=$(cd "$2" && pwd)/root/lib/apk/db/installed out=$(cd "$3" && pwd)
get() { curl -fsSL --retry 3 -o "$out/$1" "$2"; }

read -r url sha256 < <(python3 -c '
import json, sys
kernel = json.load(open(sys.argv[1]))["kernel"]
print(kernel["source_url"], kernel["sha256"])' "$kernel/kernel/manifest.json")
get "${url##*/}" "$url"
echo "$sha256  $out/${url##*/}" | sha256sum -c --quiet -

name=gemini-pda-linux-$(git -C "$kernel" rev-parse --short=7 HEAD)
git -C "$kernel" archive --format=tar.gz --prefix="$name/" -o "$out/$name.tar.gz" HEAD

# Alpine records which commit of its recipes each package was built from.
read -r version commit < <(awk -v RS= '/(^|\n)P:busybox-static\n/' "$apk" |
	awk -F: '$1 == "V" { v = $2 } $1 == "c" { c = $2 } END { print v, c }')
alpine=busybox-$version-alpine.tar.gz
# From Alpine's mirror: its own server refuses GitHub's machines.
aports=$(mktemp -d)
trap 'rm -rf "$aports"' EXIT
git init -q --bare "$aports"
git -C "$aports" fetch -q --depth 1 --filter=blob:none https://github.com/alpinelinux/aports.git "$commit"
git -C "$aports" remote add origin https://github.com/alpinelinux/aports.git
git -C "$aports" config remote.origin.promisor true
git -C "$aports" archive --format=tar.gz --prefix=aports/ -o "$out/$alpine" "$commit" main/busybox
busybox=busybox-${version%-r*}.tar.bz2
get "$busybox" "https://busybox.net/downloads/$busybox"
sum=$(tar -xzOf "$out/$alpine" --wildcards '*/main/busybox/APKBUILD' | grep -E "^[\"[:space:]]*[0-9a-f]{128}  $busybox\"?$" | grep -oE '[0-9a-f]{128}')
echo "$sum  $out/$busybox" | sha512sum -c --quiet -
ls -l "$out"
