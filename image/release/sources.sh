#!/bin/bash
# SPDX-License-Identifier: MIT
# Collects the sources of what is in the public boot image and no recipe of ours carries:
# BusyBox, with Alpine's recipe.
# usage: image/release/sources.sh PARENT_WORKDIR OUTPUT_DIR
#   PARENT_WORKDIR  build-parent.sh's, for the BusyBox that it took from Alpine
set -euo pipefail
[ "$#" -eq 2 ] || { sed -n '5,6p' "$0" >&2; exit 2; }
mkdir -p "$2"
apk=$(cd "$1" && pwd)/root/lib/apk/db/installed out=$(cd "$2" && pwd)
get() { curl -fsSL --retry 3 -o "$out/$1" "$2"; }

# Alpine records which commit of its recipes each package was built from.
read -r version commit < <(awk -v RS= '/(^|\n)P:busybox-static\n/' "$apk" |
	awk -F: '$1 == "V" { v = $2 } $1 == "c" { c = $2 } END { print v, c }')
alpine=busybox-$version-alpine.tar.gz
# From Alpine's mirror: its own server refuses GitHub's machines.
aports=$(mktemp -d)
trap 'rm -rf "$aports"' EXIT
git init -q --bare "$aports"
fetch() { "$@" git -C "$aports" fetch -q --depth 1 --filter=blob:none https://github.com/alpinelinux/aports.git "$commit"; }
if ! fetch; then
	# Seen on GitHub's machines, as root only so far: say what the connection does, and try as the caller.
	getent ahosts github.com >&2 || true
	curl -sS -o /dev/null -w 'curl as root: %{remote_ip} %{http_code}\n' https://github.com/ >&2 || true
	git config --list --show-origin | grep -iE 'proxy|insteadof|http\.' >&2 || true
	chown -R "${SUDO_USER:-root}" "$aports"
	fetch runuser -u "${SUDO_USER:-root}" --
	chown -R root "$aports"
fi
git -C "$aports" remote add origin https://github.com/alpinelinux/aports.git
git -C "$aports" config remote.origin.promisor true
git -C "$aports" archive --format=tar.gz --prefix=aports/ -o "$out/$alpine" "$commit" main/busybox
busybox=busybox-${version%-r*}.tar.bz2
get "$busybox" "https://busybox.net/downloads/$busybox"
sum=$(tar -xzOf "$out/$alpine" --wildcards '*/main/busybox/APKBUILD' | grep -E "^[\"[:space:]]*[0-9a-f]{128}  $busybox\"?$" | grep -oE '[0-9a-f]{128}')
echo "$sum  $out/$busybox" | sha512sum -c --quiet -
ls -l "$out"
