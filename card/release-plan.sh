#!/bin/bash
# SPDX-License-Identifier: MIT
# Says which packages a release has to build: those whose version is not published yet. What is
# published under a version never changes, so a Gemini's list and its downloads always agree.
# usage: card/release-plan.sh [OUTPUT_DIR]
# Prints the directories under packages/ to build, one per line. With OUTPUT_DIR, also fetches
# the other packages and their sources there, checked with this project's Ed25519 key.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
url=${GEMINI_REPO:-https://github.com/ixoo/gemini-pda-arch/releases/download/packages}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
get() { curl -fsSL --retry 3 -o "$2" "$url/${1##*/}"; }
get SHA256SUMS "$work/SHA256SUMS"
get SHA256SUMS.sig "$work/SHA256SUMS.sig"
gpg -q --homedir "$work" --dearmor <"$here/packages/gemini-base/gemini.gpg" >"$work/key.gpg"
gpgv -q --keyring "$work/key.gpg" "$work/SHA256SUMS.sig" "$work/SHA256SUMS" 2>"$work/log" ||
	{ cat "$work/log" >&2; echo "release-plan: the published SHA256SUMS is not signed by our key" >&2; exit 1; }

keep=(repo/gemini.db repo/gemini.files)
for recipe in "$here"/packages/*/PKGBUILD; do
	# shellcheck disable=SC1090,SC2154 # this repository's own recipes
	version=$(. "$recipe" && echo "$pkgname-$pkgver-$pkgrel")
	mapfile -t files < <(awk '{ print $2 }' "$work/SHA256SUMS" |
		grep -E "^(repo/${version//./\\.}-(any|aarch64)\.pkg|sources/${version//./\\.}\.src)\.tar\.[a-z]+$" || true)
	case ${#files[@]} in
	0) basename "$(dirname "$recipe")" ;;
	2)
		keep+=("${files[@]}")
		[ "${version%-*-*}" != gemini-boot ] ||
			mapfile -t -O "${#keep[@]}" keep < <(awk '$2 ~ /^sources\// && $2 !~ /\.src\.tar\./ { print $2 }' "$work/SHA256SUMS")
		;;
	*) echo "release-plan: $version is published incompletely" >&2; exit 1 ;;
	esac
done
[ "$#" -gt 0 ] || exit 0
mkdir -p "$1/repo" "$1/sources"
for file in "${keep[@]}"; do get "$file" "$1/$file"; done
printf '%s\n' "${keep[@]}" | awk 'NR == FNR { keep[$1]; next } $2 in keep' - "$work/SHA256SUMS" |
	(cd "$1" && sha256sum -c --quiet -)
