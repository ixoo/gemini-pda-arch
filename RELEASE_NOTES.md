Arch Linux ARM on a microSD card for the Gemini PDA, with a mainline Linux 7.3.8 kernel and a Wayland desktop. Your Gemian stays as it is.

**Already installed?** Run `sudo pacman -Syu`, then restart. The boot image is new.

## New

- **The second kind of screen, to test.** Some Geminis have a Solomon SSD2092 screen in place of the Novatek NT36672, and showed stripes once the desktop's display started. At start, the loader records which screen it found; the kernel now reads that and drives the one that is there, so the same system is for both. No real SSD2092 screen has run it yet. Its touchscreen does not work: that needs a driver of its own. If you have one, [issue 5](https://github.com/ixoo/gemini-pda-arch/issues/5) says how to test it.
- **For the NT36672 nothing changes.** It gets the same settings as before.

The settings of the SSD2092 are those of Planet Computers' own kernel, checked against what the [bsg100](https://github.com/bsg100/gemini-linux) project read on a running one. [hzykiss](https://github.com/hzykiss/PlanetGeminiPDALinux) found that the lanes to the screen have to be set up again after a command that times out. Thank you both, and Barry Price for the report.

Everything else is as in [v2.4.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.1), with faster app starts after a restart, and [v2.4.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.0), with each Gemini's own Bluetooth address and faster GPS fixes.

> **This is unfinished software. You use it at your own risk.** It can lose your data, stop working or damage your device, and it comes with no warranty and no promise of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

**[How to install it](https://github.com/ixoo/gemini-pda-arch#install-it).** You need a Gemini with Gemian, a microSD card of 8 GB or more, which is erased, the charger and about half an hour. To undo it, run `sudo ./gemini-install restore` in Gemian.

## What works

Display and touch, the keyboard with its Fn layer, sound, Wi-Fi, Bluetooth audio, the front camera in the browser, GPS under open sky, hardware video decoding, sleep, and updates with `pacman`. The [support matrix](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md) has each one with its limits.

**Not there:** calls, SMS and mobile data, the rear camera if your model has one, WPA3 and company Wi-Fi networks, and an external display.

## Signed, with a post-quantum signature too

The installer and the package list, which holds the checksum of every package, have two signatures: Ed25519, which `pacman` checks, and ML-DSA-87, a post-quantum one. The installer and the installed system want both. [Fingerprints and how to check the installer](https://github.com/ixoo/gemini-pda-arch#signatures). Packages from Arch Linux ARM itself, most of the system, have conventional signatures only.

## What was tested

New in this release:

- **In the emulated Gemini,** with the kernel's display modules and each of the two screen names, and with none: the SSD2092 name gives that screen's timings, and the others give the NT36672's, equal to those of v2.4.1. The display also went off and on again with each. The emulator checks the settings, not a picture on a real screen.
- **On the author's Gemini, an NT36672,** with the trial build of this release: it names its screen in the kernel log, no new display message came up against v2.4.1, the picture is right, the screen goes off and on with the lid, and touch works.
- **On a real SSD2092:** not yet.

[v2.4.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.1) and [v2.4.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.0) say how their changes were tested.

Apart from copying the Bluetooth record and saying which screen it found, the installer has not changed since [v2.3.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.0), whose notes say how it was tested. It was not run again on a Gemini with these packages. [v2.3.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.1) says how its changes were tested.

`boot3` is untried on a real Gemini.

Before v2.1.0, whose installer differs only in the names of the files it uses:

- On the author's Gemini, a Wi-Fi model: the installer from Gemian, the first start with its pages, the desktop, and Gemian again after it, with the right date. It was a trial build of v2.1.0, signed with trial keys and from before the choice of boot partition; its card needed one correction by hand, which the installer now makes itself.
- On a copy of a real Gemian, in a virtual machine: the whole installation, the saving of `boot2`, and `restore`, which put it back byte for byte. The installer refused changed packages, missing signatures and a list without a valid post-quantum signature, and left `boot2` alone. The choice of boot partition, with nine combinations of what the three can hold, ran on stand-ins for them, and on the author's Gemini up to the question about erasing the card.
- In the emulated Gemini: the first start of the card that the installer made, to the desktop, also after the power was cut while the packages installed; then updates, with the same refusals, and the writing of the boot image.
- On the same Gemini: the same kernel patches and the same desktop, in daily use, from a boot image with more debugging options and a card set up by hand.

Details are in the [test record](https://github.com/ixoo/gemini-pda-experiments/tree/main/2026-12-14-gemini-installer). `restore` has run on one real Gemini, after v2.1.0. Never tested on the 4G model, or on any other unit. If you try it, the [testing guide](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/TESTING_GUIDE.md) says what helps most, and how to report it.

The [packages release](https://github.com/ixoo/gemini-pda-arch/releases/tag/packages) holds the packages and the sources of everything.
