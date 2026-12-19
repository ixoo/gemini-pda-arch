Arch Linux ARM on a microSD card for the Gemini PDA, with a mainline Linux 7.3.8 kernel and a Wayland desktop. Your Gemian stays as it is.

**Already installed?** Run `sudo pacman -Syu`. It writes the new kernel too. When it says so, switch off and start again with the keys it shows.

## New

- **The battery level no longer drops when you unplug.** After a few minutes idle on the charger, pulling the cable could take the level down by about ten points at once, though the battery had lost nothing.
- **The GPU no longer stalls with the screen off.** On battery, the deep idle state held up drawing that was still running, long enough for the kernel to give up on it and reset the GPU at times.
- **One command, `gemini`,** for what is special to the Gemini. `gemini help` lists what it can do. Two commands have new names, with no aliases:

  | Before | Now |
  | --- | --- |
  | `sudo gemini-boot` | `sudo gemini boot write` |
  | `sudo gemini-battery-calibrate` | `sudo gemini battery calibrate` |

  Only your own scripts or notes need a change. [MIGRATING.md](https://github.com/ixoo/gemini-pda-arch/blob/main/MIGRATING.md) has the details.
- **You can build kernel modules.** The kernel is now a package like any other, `linux-gemini`, with its headers in `linux-gemini-headers`. A module you build stays on the card across starts; build it again after a kernel update. [How to](https://github.com/ixoo/gemini-pda-arch#install-it).

**Use this release's installer** for a new card. An older one stops before it writes the boot partition, because a file it looks for has moved.

What else is recent is in the notes of [v2.2.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.2.0), in which kernel updates write themselves, and [v2.1.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.1.1).

> **This is unfinished software. You use it at your own risk.** It can lose your data, stop working or damage your device, and it comes with no warranty and no promise of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

**[How to install it](https://github.com/ixoo/gemini-pda-arch#install-it).** You need a Gemini with Gemian, a microSD card of 8 GB or more, which is erased, the charger and about half an hour. To undo it, run `sudo ./gemini-install restore` in Gemian.

## What works

Display and touch, the keyboard with its Fn layer, sound, Wi-Fi, Bluetooth audio, the front camera in the browser, GPS under open sky, hardware video decoding, sleep, and updates with `pacman`. The [support matrix](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md) has each one with its limits.

**Not there:** calls, SMS and mobile data, the rear camera if your model has one, WPA3 and company Wi-Fi networks, and an external display.

## Signed, with a post-quantum signature too

The installer and the package list, which holds the checksum of every package, have two signatures: Ed25519, which `pacman` checks, and ML-DSA-87, a post-quantum one. The installer and the installed system want both. [Fingerprints and how to check the installer](https://github.com/ixoo/gemini-pda-arch#signatures). Packages from Arch Linux ARM itself, most of the system, have conventional signatures only.

## What was tested

New in this release, with trial builds of it:

- **Battery level:** three unplugs on the author's Gemini, each after more than five minutes idle on the charger, at 100 %. No jump. The jump had been seen at 85 %, where it was not tried again; a replay of recorded readings has none.
- **GPU:** the same drawing with the screen off and the deep idle state allowed, four minutes before and after. Before, 115 of 2,061 jobs took over 300 ms, up to 506; after, none of 4,816 took over 43. With nothing to draw, the Gemini still spent 35 of 40 seconds in that state. Timeouts with the screen on, seen once in a video call, have another cause, which is not known.
- **The update:** `pacman` wrote and checked the new boot image on the author's Gemini, three times, from one kernel to another. The last of them is the image of this release, built on trial: it started from `boot2` with no new kernel warnings, and the GPU check passed again on it, for a minute each way.
- **The `gemini` command:** its help, its errors and `gemini boot write`, on the author's Gemini. Not a whole `gemini battery calibrate`, which takes a charge cycle.
- **The installer,** on a copy of a real Gemian in a virtual machine: the whole installation, then `restore`, which put `boot2` back byte for byte. The other boot partitions kept their contents. The card it made then started in an [emulated Gemini](https://github.com/ixoo/gemini-pda-qemu), from the first start's pages to the desktop, and again after switching off.
- **Kernel modules:** in the emulated Gemini, a small one, built with the headers package and named in `/etc/modules-load.d`, was still there after a restart and loaded. Not tried on a real Gemini.

`boot3` is untried on a real Gemini.

Before v2.1.0, whose installer differs only in the names of the files it uses:

- On the author's Gemini, a Wi-Fi model: the installer from Gemian, the first start with its pages, the desktop, and Gemian again after it, with the right date. It was a trial build of v2.1.0, signed with trial keys and from before the choice of boot partition; its card needed one correction by hand, which the installer now makes itself.
- On a copy of a real Gemian, in a virtual machine: the whole installation, the saving of `boot2`, and `restore`, which put it back byte for byte. The installer refused changed packages, missing signatures and a list without a valid post-quantum signature, and left `boot2` alone. The choice of boot partition, with nine combinations of what the three can hold, ran on stand-ins for them, and on the author's Gemini up to the question about erasing the card.
- In the emulated Gemini: the first start of the card that the installer made, to the desktop, also after the power was cut while the packages installed; then updates, with the same refusals, and the writing of the boot image.
- On the same Gemini: the same kernel patches and the same desktop, in daily use, from a boot image with more debugging options and a card set up by hand.

Details are in the [test record](https://github.com/ixoo/gemini-pda-experiments/tree/main/2026-12-14-gemini-installer). `restore` has run on one real Gemini, after v2.1.0. Never tested on the 4G model, or on any other unit. If you try it, the [testing guide](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/TESTING_GUIDE.md) says what helps most, and how to report it.

The [packages release](https://github.com/ixoo/gemini-pda-arch/releases/tag/packages) holds the packages and the sources of everything.
