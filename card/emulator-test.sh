#!/bin/bash
# SPDX-License-Identifier: MIT
# Tests built packages in the emulated Gemini (https://github.com/ixoo/gemini-pda-qemu): makes a
# card as gemini-install does, from them and Arch Linux ARM, and lets try-root.py start it from
# their boot image. The first start installs the packages, then the test checks the desktop.
# usage: sudo emulator-test.sh REPO_DIR QEMU_DIR WORK_DIR
#   REPO_DIR  the packages with their list, as build-packages.sh leaves them in OUTPUT_DIR/repo
#   QEMU_DIR  a checkout of gemini-pda-qemu, built with its build.sh
#   WORK_DIR  new; gets the card, and in run/ the logs and pictures of the test
#
# Unlike a real card: no firmware from Gemian, so sound, Wi-Fi, Bluetooth and GPS have none, and
# the list is not checked against a signature, as it is not signed yet. Any Linux host with
# pacman will do, also one that is not aarch64: its pacman only downloads, as gemini-install's
# does, and nothing runs on the card before the emulator starts it.
set -euo pipefail

FINGERPRINT=68B3537F39A313B3E574D06777193F152BDBE6A6
URL=http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz
ROOT_TYPE=b921b045-1df0-41c3-af44-4c6f280d3fae
# As in gemini-install.
PACKAGES=(iwd iw wireless-regdb sudo gemini-base gemini-boot gnss-mt6797d)
REPO=https://github.com/ixoo/gemini-pda-arch/releases/download/packages

[ "$#" -eq 3 ] || { sed -n '6,9p' "$0" >&2; exit 2; }
[ "$(id -u)" = 0 ] || { echo "emulator-test: run as root" >&2; exit 2; }
here=$(cd "$(dirname "$0")/.." && pwd)
repo=$(cd "$1" && pwd)
qemu=$(cd "$2" && pwd)
mkdir "$3"
work=$(cd "$3" && pwd)
root=$work/card

tarball=$work/${URL##*/}
curl -fsSL --retry 3 -o "$tarball" "$URL"
curl -fsSL --retry 3 -o "$tarball.sig" "$URL.sig"
keys=$work/keys
mkdir -m 700 "$keys"
gpg -q --homedir "$keys" --batch --import "$here/install/archlinuxarm.asc" 2>/dev/null
gpg -q --homedir "$keys" --batch --export "$FINGERPRINT" >"$keys/key.gpg"
gpgv -q --keyring "$keys/key.gpg" "$tarball.sig" "$tarball" 2>"$keys/log" ||
	{ cat "$keys/log" >&2; echo "emulator-test: signature check failed" >&2; exit 1; }
mkdir "$root"
bsdtar -xpf "$tarball" -C "$root" --exclude './boot/*' \
	--exclude './usr/lib/modules/*' --exclude './usr/lib/firmware/*'
rm "$tarball" "$tarball.sig"

# The card's pacman.conf as gemini-install writes it, with this repository for the download.
conf=$root/etc/pacman.conf
sed -i 's/^#\?IgnorePkg *=.*/IgnorePkg = linux-aarch64 linux-firmware* mkinitcpio*/' "$conf"
awk -v repo="$REPO" '$0 == "[core]" {
	print "# The Gemini PDA project: packages for this device, and Arch ones with a patch."
	print "# They and their list are signed with the key in /usr/share/pacman/keyrings/gemini.gpg."
	print "[gemini]\nSigLevel = Required"
	print "Server = " repo "\n" } { print }' "$conf" >"$conf.new"
mv "$conf.new" "$conf"
# The same for the host's pacman, with this repository for the download: its paths on the card,
# and no options that pacman 6 does not know.
sed -e 's,^Include *= */etc/,Include = '"$root"'/etc/,' -e '/^CheckSpace/d' -e '/^DownloadUser/d' \
	-e '/^DisableSandbox/d' \
	-e '/^\[gemini\]/,/^$/{s/^SigLevel.*/SigLevel = Never/;s,^Server.*,Server = file://'"$repo"',}' \
	"$conf" >"$work/pacman.conf"
# Arch Linux ARM's keys, trusted as the card's own list says, in a key store of their own. With gpg
# itself, as Debian's pacman-key needs parts of makepkg.
mkdir -m 700 "$keys/pacman"
gpg -q --homedir "$keys/pacman" --batch --import "$root/usr/share/pacman/keyrings/archlinuxarm.gpg" 2>/dev/null
sed -n 's/^\([0-9A-F]\{40\}\):.*/\1:6:/p' "$root/usr/share/pacman/keyrings/archlinuxarm-trusted" |
	gpg -q --homedir "$keys/pacman" --batch --import-ownertrust
pacman --config "$work/pacman.conf" --root "$root" --dbpath "$root/var/lib/pacman" \
	--cachedir "$root/var/cache/pacman/pkg" --gpgdir "$keys/pacman" --arch aarch64 \
	--noconfirm --needed -Syuw "${PACKAGES[@]}"
gpgconf --homedir "$keys/pacman" --kill all
mkdir -p "$root/var/lib/gemini" "$root/etc/gemini"
echo "${PACKAGES[*]}" >"$root/var/lib/gemini/finish-packages"
install -m 755 "$here/install/finish-root" "$root/var/lib/gemini/finish-root"
echo 'boot2 boot' >"$root/etc/gemini/boot-partitions"
bsdtar -xOf "$root"/var/cache/pacman/pkg/gemini-boot-*-any.pkg.tar.xz usr/lib/gemini/boot2.img >"$work/boot2.img"

# One partition, as gemini-install makes it, on a card of 8 GB.
card=$work/card.img
truncate -s 8G "$card"
sgdisk -a 8192 -o -n1:0:0 -c1:gemini-arch -t1:"$ROOT_TYPE" "$card" >/dev/null
read -r first last < <(sgdisk -i 1 "$card" | awk '/^First sector/{f=$3} /^Last sector/{l=$3} END{print f, l}')
fs=$work/root.ext4
mkfs.ext4 -q -L gemini-arch -O ^orphan_file,^metadata_csum_seed -d "$root" "$fs" "$(( (last - first + 1) / 2 ))k"
tune2fs -o nodelalloc "$fs" >/dev/null
dd if="$fs" of="$card" bs=512 seek="$first" conv=notrunc,sparse status=none
rm "$fs"

"$qemu/try-root.py" "$work/boot2.img" "$card" "$work/run" --first-boot "$work/prepared.qcow2"
