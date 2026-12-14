# gemini-pda-arch

> **This is unfinished software. You use it at your own risk.** It has been tested on one Gemini. It
> can lose your data, stop working or damage your device, and it comes with no warranty and no promise
> of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

This repository builds the Arch Linux ARM system for the Gemini PDA, a 2018 pocket computer with a
keyboard and a MediaTek MT6797 chip. It runs on a mainline Linux kernel, with the Umbriel compositor
and the Noctalia desktop.

[What works and what doesn't](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md),
the device facts and the safety rules are in [gemini-pda-mainline](https://github.com/ixoo/gemini-pda-mainline).
The kernel is in [gemini-pda-linux](https://github.com/ixoo/gemini-pda-linux).

## Install it

You need:

- a Gemini PDA that starts Gemian, its Debian system, with Wi-Fi working;
- a microSD card of 8 GB or more, which is **erased**;
- the charger, and about an hour.

Everything happens on the Gemini; no computer is needed. The installer makes the card from Arch Linux
ARM's own files, takes the Wi-Fi and other firmware from your own Gemian, and writes one partition of
the Gemini's storage, `boot2`, after saving what it holds. Gemian stays as it is, and starts as before.

1. Read the [safety rules](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/SAFETY.md) and
   back up your Gemini.
2. In Gemian, open a terminal and get the installer from the
   [latest release](https://github.com/ixoo/gemini-pda-arch/releases):

   ```
   curl -fLO https://github.com/ixoo/gemini-pda-arch/releases/download/v2-beta1/gemini-installer.tar.gz
   tar xf gemini-installer.tar.gz
   cd gemini-installer
   sudo ./gemini-install
   ```

3. Read what it says, and answer its two questions. It downloads about 1.5 GB.
4. Power the Gemini off. Hold the silver side key, switch the Gemini on with Esc, and keep the side key
   held until the screen shows text. Leave the charger connected.
5. The first start installs the packages, which takes a while, then asks for a keyboard layout, a time
   zone, a name, a user and a Wi-Fi country.

If the power goes during the first start, start again the same way: it repeats the step. If it stops with an
error twice, start Gemian and run the installer again.

**To start Gemian**, switch the Gemini on without the side key.

**To undo it**, start Gemian and run `sudo ./gemini-install restore` in the same folder. It puts back
what `boot2` held.

**To update**, run `sudo pacman -Syu`. When that brings a new `gemini-boot`, run `sudo gemini-boot` to
write the new boot image.

The card has no known password and no SSH server running. The project's own packages come over HTTPS from
this repository's releases and are not signed.

## What is here

| Path | What it does |
| --- | --- |
| [install/](install) | What runs on the Gemini: the installer, the first start's package step, and the copy of the firmware from Gemian |
| [packages/](packages) | Arch recipes: `gemini-base` (setup, power, desktop defaults), `gemini-boot` (the boot image and its writer), the GNSS daemon, the VA-API video driver, and patched Umbriel, Noctalia, libcamera, libplacebo and mpv |
| [card/](card) | Builds the packages and the pacman repository; also a script that takes the firmware from Planet Computers' own download |
| [image/](image) | Builds the boot image: a kernel, a device tree and a small system in memory that starts the card |
| [image/release/](image/release) | The public version of that small system, from Alpine Linux packages |

## Build it

All of it needs an arm64 Linux host, apart from step 2.

1. `image/release/build-parent.sh WORKDIR` makes the base of the small system and its tools.
2. `image/compose-station.py --public PACKAGE PARENT TOOLS OUTPUT` makes the boot image. `PACKAGE` is a
   kernel package from [gemini-pda-linux](https://github.com/ixoo/gemini-pda-linux) whose release name
   ends in `-gemini-a53-release`.
3. `sudo card/build-packages.sh CACHE BOOT2_IMAGE OUTPUT` builds every package, with the boot image in
   `gemini-boot`. `OUTPUT/repo` is the pacman repository and `OUTPUT/sources` holds the sources of what is
   in it.

To try a build before it is published, serve `OUTPUT/repo` over HTTP and give its address to the
installer: `sudo GEMINI_REPO=http://... ./gemini-install`.

Without `--public`, `compose-station.py` makes the author's own image, from a private base that holds keys
and firmware.

No firmware, keys or calibration data are in this repository or in the packages. Never publish a card that
was installed: it holds your device's firmware.

## History

The files and their history come from gemini-pda-mainline, where they were under `experiments/` until
December 2026. Commits kept only these files, so they have new hashes. A comment or commit message that
names a path under `experiments/` means [gemini-pda-experiments](https://github.com/ixoo/gemini-pda-experiments);
`configs/` or a patch number means [gemini-pda-linux](https://github.com/ixoo/gemini-pda-linux); `docs/`, or a
commit that is not here, means gemini-pda-mainline. "The owner" is the project's author, and "the station" is their Gemini.

## Checks

`./check` looks for personal paths, keys, MAC addresses, images and firmware, and runs ShellCheck. Run
it before you commit.

## Contributing

There is no agreement to sign. Your contribution has the license of the file it changes, and
[MIT](LICENSE) for a new file that states none. Sign off every commit with `git commit -s`: it
certifies that you may submit the work under that license
([Developer Certificate of Origin](https://developercertificate.org/)).

## License

[MIT](LICENSE), with two exceptions:

- a file that states another license has that one;
- a patch has the license of the code it changes.

A package recipe's license is separate from that of the program it builds.

No firmware is included. This project is not affiliated with Planet Computers, MediaTek, Google or
Arch Linux ARM.
