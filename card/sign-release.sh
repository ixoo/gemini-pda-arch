#!/bin/bash
# SPDX-License-Identifier: MIT
# Pack the installer and sign a release, after build-packages.sh.
# usage: card/sign-release.sh OUTPUT_DIR <SECRET_KEYS
#   OUTPUT_DIR   what build-packages.sh made; the installer goes to OUTPUT_DIR/installer
#   SECRET_KEYS  the armored GnuPG key of packages/gemini-base/gemini.gpg, then the PEM key of
#                gemini-mldsa.pub, one after the other
#
# Two signatures, and the Gemini wants both: Ed25519, which pacman checks, and ML-DSA-87, which is
# made for an age with quantum computers and which packages/gemini-base/verify-list checks.
# It needs gpg, python3 and OpenSSL 3.5 or later; OPENSSL=PROGRAM names another one than the host's.
# The keys are read from standard input and held in memory only, while nothing else is built.
set -euo pipefail
umask 022
[ "$#" -eq 1 ] && [ -d "$1/repo" ] && [ ! -t 0 ] || { sed -n '4,7p' "$0" >&2; exit 2; }
here=$(cd "$(dirname "$0")/.." && pwd)
out=$(cd "$1" && pwd)
base=$here/packages/gemini-base
fingerprint=$(cut -d: -f1 "$base/gemini-trusted")
openssl=${OPENSSL:-openssl}

home=$(mktemp -d /dev/shm/sign.XXXXXX)
trap 'gpgconf --homedir "$home" --kill all; rm -rf "$home"' EXIT
cat >"$home/in"
sed -n '/BEGIN PGP/,/END PGP/p' "$home/in" | gpg -q --homedir "$home" --batch --import 2>/dev/null || true
sed -n '/BEGIN PRIVATE/,/END PRIVATE/p' "$home/in" >"$home/mldsa.pem"
rm "$home/in"
gpg --homedir "$home" --batch --list-secret-keys --with-colons 2>/dev/null | grep "^fpr:.*:$fingerprint:" >/dev/null ||
	{ echo "sign-release: the key of $base/gemini.gpg is missing" >&2; exit 1; }
"$openssl" pkey -in "$home/mldsa.pem" -pubout 2>/dev/null | cmp -s - "$base/gemini-mldsa.pub" ||
	{ echo "sign-release: the key of $base/gemini-mldsa.pub is missing" >&2; exit 1; }

# Checked the way the Gemini does it, with the public keys it has.
gpg --homedir "$home" --dearmor <"$base/gemini.gpg" >"$home/public.gpg"
sign() {
	gpg -q --homedir "$home" --batch --yes --local-user "$fingerprint" --detach-sign --output "$1.sig" "$1"
	gpgv -q --keyring "$home/public.gpg" "$1.sig" "$1" 2>/dev/null || { echo "sign-release: $1 did not verify" >&2; exit 1; }
}
mldsa() { # FILE SIGNATURE
	"$openssl" pkeyutl -sign -inkey "$home/mldsa.pem" -rawin -in "$1" -out "$2"
	"$openssl" pkeyutl -verify -pubin -inkey "$base/gemini-mldsa.pub" -rawin -in "$1" -sigfile "$2" >/dev/null ||
		{ echo "sign-release: $1 did not verify" >&2; exit 1; }
}

rm -rf "$out/installer"
pack=$out/installer/gemini-installer
mkdir -p "$pack"
cp "$here/install"/* "$here/packages/gemini-boot/flash-boot2" "$here/LICENSE" \
	"$base/gemini.gpg" "$base/gemini-trusted" "$base/gemini-mldsa.pub" "$base/verify-list" "$pack/"
chmod -R go+rX "$pack"
tar -C "$out/installer" --owner=root:0 --group=root:0 -czf "$out/installer/gemini-installer.tar.gz" gemini-installer
rm -r "$pack"
sign "$out/installer/gemini-installer.tar.gz"
mldsa "$out/installer/gemini-installer.tar.gz" "$out/installer/gemini-installer.tar.gz.mldsa"

# The list's ML-DSA signature goes inside it, where its gzip header has room for an extra field:
# list and signature then always arrive together, and other programs skip it.
gzip -dc "$out/repo/gemini.db" >"$home/list"
mldsa "$home/list" "$home/list.mldsa"
python3 - "$home/list" "$home/list.mldsa" "$out/repo/gemini.db" <<'PY'
import struct, sys, zlib
data, signature = (open(name, "rb").read() for name in sys.argv[1:3])
deflate = zlib.compressobj(9, zlib.DEFLATED, -15)
field = b"GP" + struct.pack("<H", len(signature)) + signature
with open(sys.argv[3], "wb") as out:
    out.write(b"\x1f\x8b\x08\x04" + bytes(5) + b"\xff" + struct.pack("<H", len(field)) + field
              + deflate.compress(data) + deflate.flush()
              + struct.pack("<II", zlib.crc32(data), len(data)))
PY

rm -f "$out"/repo/*.sig
for file in "$out"/repo/*; do sign "$file"; done
(cd "$out" && sha256sum repo/* sources/* >SHA256SUMS)
sign "$out/SHA256SUMS"
echo "signed by $fingerprint and gemini-mldsa.pub"
