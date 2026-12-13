# gemini-pda-arch

> **This is unfinished software. You use it at your own risk.** It has been tested on one Gemini. It
> can lose your data, stop working or damage your device, and it comes with no warranty and no promise
> of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

This repository builds the Arch Linux ARM system for the Gemini PDA, a 2018 pocket computer with a
keyboard and a MediaTek MT6797 chip. It runs on a mainline Linux kernel, with the Umbriel compositor
and the Noctalia desktop.

**There is no release yet, and no supported way to install this.** The scripts are here for reading
and for work on the system. The kernel, the device facts, the tests and the safety rules are in
[gemini-pda-mainline](https://github.com/ixoo/gemini-pda-mainline). Read its
[safety rules](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/SAFETY.md) before you write
anything to a device.

## What is here

| Path | What it does |
| --- | --- |
| [packages/](packages) | Arch recipes: `gemini-base` (setup, drivers, power, desktop defaults), the GNSS daemon, the VA-API video driver, and patched Umbriel, Noctalia, libcamera, libplacebo and mpv |
| [card/](card) | Builds the microSD system, and copies the device's firmware onto it |
| [image/](image) | Builds the boot image: a kernel, a device tree and a small system in memory that starts the card |
| [image/release/](image/release) | The public version of that small system, from Alpine packages pinned by checksum |

## How it fits together

1. `image/release/build-parent.sh WORKDIR` makes the base of the small system and its tools. It needs
   an arm64 Linux host. It stops today: Alpine has replaced two of the pinned packages, `busybox-static`
   and `zstd-libs`, and the pins need an update.
2. `image/compose-station.py PACKAGE PARENT TOOLS OUTPUT KEY.pub` makes the boot image. `PACKAGE` is a
   kernel package from gemini-pda-mainline whose release name ends in `-gemini-a53-release`. Your SSH
   public key goes into the image.
3. `sudo card/build-card.sh CACHE OUTPUT` makes the card image, with every package built from
   `packages/`. It needs an arm64 Linux host too.
4. `card/planet-firmware` fetches the device's firmware from Planet Computers, or
   `card/gemian-firmware` takes it from your own Gemian, and puts it on the card.

Without a key, `compose-station.py` makes the author's own image instead, from a kernel whose release
name ends in `-gemini-a53-station` and a private base that holds keys and firmware. That base is not
published, so use the `release/` path.

No firmware, keys or calibration data are in this repository. Never publish an image or a card that
holds your key or your device's firmware.

## History

The files and their history come from gemini-pda-mainline, where they were under `experiments/` until
December 2026. Commits kept only these files, so they have new hashes. A comment or commit message that
names a path under `docs/`, `configs/` or `experiments/`, a patch number, or a commit that is not here
means gemini-pda-mainline. "The owner" is the project's author, and "the station" is their Gemini.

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
