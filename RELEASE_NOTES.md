Arch Linux ARM on a microSD card for the Gemini PDA, with a mainline Linux 7.3.8 kernel and a Wayland desktop. Your Gemian stays as it is.

**Use this one, not v2.0.0.** The installer of v2.0.0 erased the card and then stopped on every Gemini.

## New

- **The installer works on a real Gemini.** Gemian's old kernel lacks a call that the signature checks need.
- **You choose the boot partition:** `boot2` or `boot3`. The installer shows what each one holds, never replaces the only copy of the Gemian you run it from, and tells you which keys start which system. A start from `boot3` has not been tried on a real Gemini yet; `boot2` has.
- **The first start is graphical:** a progress bar while the packages install, then pages for the keyboard, your city and your user, by touch or keys. You join your Wi-Fi from the desktop's bar. If the pages can't be drawn, the questions come as text, as before.
- **A power cut during the first start no longer spoils the card.** It could leave programs that had just been installed empty, so that the installation never finished.
- **Unplug the charger before you start the new system,** as the instructions now say. With it, the Gemini starts by itself in a charging mode that can't start the new system.
- **Gemian keeps the right date.** After this system had run, Gemian came up in 2094 and refused every secure download.

> **This is unfinished software. You use it at your own risk.** It can lose your data, stop working or damage your device, and it comes with no warranty and no promise of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

**[How to install it](https://github.com/ixoo/gemini-pda-arch#install-it).** You need a Gemini with Gemian, a microSD card of 8 GB or more, which is erased, the charger and about half an hour. To undo it, run `sudo ./gemini-install restore` in Gemian.

## What works

Display and touch, the keyboard with its Fn layer, sound, Wi-Fi, Bluetooth audio, the front camera in the browser, GPS under open sky, hardware video decoding, sleep, and updates with `pacman`. The [support matrix](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md) has each one with its limits.

**Not there:** calls, SMS and mobile data, the rear camera if your model has one, WPA3 and company Wi-Fi networks, and an external display.

## Signed, with a post-quantum signature too

The installer and the package list, which holds the checksum of every package, have two signatures: Ed25519, which `pacman` checks, and ML-DSA-87, a post-quantum one. The installer and the installed system want both. [Fingerprints and how to check the installer](https://github.com/ixoo/gemini-pda-arch#signatures). Packages from Arch Linux ARM itself, most of the system, have conventional signatures only.

## What was tested

- On the author's Gemini, a Wi-Fi model: the installer from Gemian, the first start with its pages, the desktop, and Gemian again after it, with the right date. It was a trial build of this release, signed with trial keys and from before the choice of boot partition; its card needed one correction by hand, which the installer now makes itself.
- On a copy of a real Gemian, in a virtual machine: the whole installation, the saving of `boot2`, and `restore`, which put it back byte for byte. The installer refused changed packages, missing signatures and a list without a valid post-quantum signature, and left `boot2` alone. The choice of boot partition, with nine combinations of what the three can hold, ran on stand-ins for them, and on the author's Gemini up to the question about erasing the card.
- In an [emulated Gemini](https://github.com/ixoo/gemini-pda-qemu): the first start of the card that the installer made, to the desktop, also after the power was cut while the packages installed; then updates, with the same refusals, and the writing of the boot image.
- On the same Gemini: the same kernel patches and the same desktop, in daily use, from a boot image with more debugging options and a card set up by hand.

Details are in the [test record](https://github.com/ixoo/gemini-pda-experiments/tree/main/2026-12-14-gemini-installer). `restore` has not run on a real Gemini. Never tested on the 4G model, or on any other unit. If you try it, the [testing guide](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/TESTING_GUIDE.md) says what helps most, and how to report it.

The [packages release](https://github.com/ixoo/gemini-pda-arch/releases/tag/packages) holds the packages and the sources of everything.
