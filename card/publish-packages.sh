#!/bin/bash
# SPDX-License-Identifier: MIT
# Put a signed OUTPUT_DIR on the release that the Gemini's updates come from. Needs gh.
# usage: card/publish-packages.sh OUTPUT_DIR
# Only what changed is sent, and the package lists last: they name the files before them.
# An old version's files stay, for lists that were read before; remove them by hand.
set -euo pipefail
[ "$#" -eq 1 ] && [ -f "$1/SHA256SUMS.sig" ] || { sed -n '4p' "$0" >&2; exit 2; }
cd "$1"
release=(packages -R ixoo/gemini-pda-arch)
there=$(gh release view "${release[@]}" --json assets -q '.assets[]|.name+" "+.digest')
send() {
	local file changed=()
	for file; do
		grep -qxF "${file##*/} sha256:$(shasum -a 256 "$file" | cut -d' ' -f1)" <<<"$there" || changed+=("$file")
	done
	[ "${#changed[@]}" -eq 0 ] || gh release upload "${release[@]}" --clobber "${changed[@]}"
}
for file in repo/*.pkg.tar.*; do
	[[ "$file" == *.sig || -f "$file.sig" ]] || { echo "publish-packages: $file is not signed" >&2; exit 1; }
done
send sources/* repo/*.pkg.tar.*
send repo/gemini.* SHA256SUMS SHA256SUMS.sig
