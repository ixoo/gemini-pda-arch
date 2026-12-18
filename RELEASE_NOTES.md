Arch Linux ARM on a microSD card for the Gemini PDA, with a mainline Linux 7.3.8 kernel and a Wayland desktop. Your Gemian stays as it is.

**Already installed?** Run `sudo pacman -Syu`. From this release on, that writes a new kernel too. When it says so, switch off and start again with the keys it shows.

## New

- **Kernel updates write themselves.** `pacman -Syu` now puts a new kernel in the boot partition, checks it and tells you to start again, in the terminal and on the desktop. Until now you also had to run `sudo gemini-boot`. If it can't be written, for example with the battery under 30 %, the update says so, and so does every login until `sudo gemini-boot` has done it.
- **The kernel before it is kept** on the card. If a new one doesn't start, you can [put the old one back from Gemian](https://github.com/ixoo/gemini-pda-arch#install-it).
- **A reminder to update**, at login and at most once a week, when the last update is more than a week old.
- Fixed: `gemini-boot` didn't recognise some running kernels, the one of v2.1.1 among them, and then used the partition that the installer wrote down.

The kernel is the one of v2.1.1, in which an alarm wakes the Gemini from sleep. What else is recent is in the notes of [v2.1.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.1.1) and [v2.1.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.1.0).

> **This is unfinished software. You use it at your own risk.** It can lose your data, stop working or damage your device, and it comes with no warranty and no promise of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

**[How to install it](https://github.com/ixoo/gemini-pda-arch#install-it).** You need a Gemini with Gemian, a microSD card of 8 GB or more, which is erased, the charger and about half an hour. To undo it, run `sudo ./gemini-install restore` in Gemian.

## What works

Display and touch, the keyboard with its Fn layer, sound, Wi-Fi, Bluetooth audio, the front camera in the browser, GPS under open sky, hardware video decoding, sleep, and updates with `pacman`. The [support matrix](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md) has each one with its limits.

**Not there:** calls, SMS and mobile data, the rear camera if your model has one, WPA3 and company Wi-Fi networks, and an external display.

## Signed, with a post-quantum signature too

The installer and the package list, which holds the checksum of every package, have two signatures: Ed25519, which `pacman` checks, and ML-DSA-87, a post-quantum one. The installer and the installed system want both. [Fingerprints and how to check the installer](https://github.com/ixoo/gemini-pda-arch#signatures). Packages from Arch Linux ARM itself, most of the system, have conventional signatures only.

## What was tested

New in this release:

- On the author's Gemini: a trial build, installed with `pacman`. The update wrote `boot2`, checked it, showed the notice on the desktop and, with the fix above, kept the image that was there. That was the same kernel again; a real Gemini has not yet gone from one kernel to another this way.
- In an [emulated Gemini](https://github.com/ixoo/gemini-pda-qemu) with v2.1.0: one `pacman -Syu` to a trial build of this release, with the signature checks off for its unsigned packages. It wrote the new kernel and kept the old one, byte for byte, and the new one started to the desktop. The notes at login came up as well.
- On stand-ins for the partitions: `gemini-boot`'s choice of partition and its refusals in 20 cases, two updates in a row, and Ctrl-C and a closed terminal during the write.
- Putting the old kernel back from Gemian was not run with the kept image. The author has often written `boot2` from Gemian in the same way. Nobody has moved a real Gemini to `boot3`, or started one from there.

The kernel was tested for v2.1.1: it started to the desktop and woke by itself from one-minute sleeps, for an alarm in the clock and for a systemd timer.

The installer is the one of v2.1.0, and was not run again. Before that release:

- On the author's Gemini, a Wi-Fi model: the installer from Gemian, the first start with its pages, the desktop, and Gemian again after it, with the right date. It was a trial build of v2.1.0, signed with trial keys and from before the choice of boot partition; its card needed one correction by hand, which the installer now makes itself.
- On a copy of a real Gemian, in a virtual machine: the whole installation, the saving of `boot2`, and `restore`, which put it back byte for byte. The installer refused changed packages, missing signatures and a list without a valid post-quantum signature, and left `boot2` alone. The choice of boot partition, with nine combinations of what the three can hold, ran on stand-ins for them, and on the author's Gemini up to the question about erasing the card.
- In the emulated Gemini: the first start of the card that the installer made, to the desktop, also after the power was cut while the packages installed; then updates, with the same refusals, and the writing of the boot image.
- On the same Gemini: the same kernel patches and the same desktop, in daily use, from a boot image with more debugging options and a card set up by hand.

Details are in the [test record](https://github.com/ixoo/gemini-pda-experiments/tree/main/2026-12-14-gemini-installer). `restore` has not run on a real Gemini. Never tested on the 4G model, or on any other unit. If you try it, the [testing guide](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/TESTING_GUIDE.md) says what helps most, and how to report it.

The [packages release](https://github.com/ixoo/gemini-pda-arch/releases/tag/packages) holds the packages and the sources of everything.
