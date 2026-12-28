Arch Linux ARM on a microSD card for the Gemini PDA, with a mainline Linux 7.4 kernel and a Wayland desktop. Your Gemian stays as it is.

**Already installed?** Run `sudo pacman -Syu`, then restart. The kernel is the same as in v2.5.0.

## New

- **Wi-Fi on Geminis without a Wi-Fi address.** Some have zeros where the factory should have written the address, and Wi-Fi never started on them. Each now gets a fixed address of its own, made from the identity of its internal storage. The factory's record is not changed, and a Gemini that has an address keeps it.
- **Networks that take both WPA2 and WPA3.** The system chose WPA3, which the Wi-Fi driver doesn't have, and could not join. It now uses WPA2 on them.
- **The second kind of screen works.** Barry Price tried [v2.5.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.5.0) on a Gemini with a Solomon SSD2092 screen: [the picture and touch are right](https://github.com/ixoo/gemini-pda-arch/issues/5). The installer no longer warns about it.

Barry found both Wi-Fi faults and what gets round them. Thank you!

Everything else is as in [v2.5.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.5.0), with Linux 7.4 and the drivers for the second screen, [v2.4.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.1), with faster app starts after a restart, and [v2.4.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.0), with each Gemini's own Bluetooth address and faster GPS fixes.

> **This is unfinished software. You use it at your own risk.** It can lose your data, stop working or damage your device, and it comes with no warranty and no promise of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

**[How to install it](https://github.com/ixoo/gemini-pda-arch#install-it).** You need a Gemini with Gemian, a microSD card of 8 GB or more, which is erased, the charger and about half an hour. To undo it, run `sudo ./gemini-install restore` in Gemian.

## What works

Display and touch, the keyboard with its Fn layer, sound, Wi-Fi, Bluetooth audio, the front camera in the browser, GPS under open sky, hardware video decoding, sleep, and updates with `pacman`. The [support matrix](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md) has each one with its limits.

**Not there:** calls, SMS and mobile data, the rear camera if your model has one, WPA3 and company Wi-Fi networks, and an external display.

## Signed, with a post-quantum signature too

The installer and the package list, which holds the checksum of every package, have two signatures: Ed25519, which `pacman` checks, and ML-DSA-87, a post-quantum one. The installer and the installed system want both. [Fingerprints and how to check the installer](https://github.com/ixoo/gemini-pda-arch#signatures). Packages from Arch Linux ARM itself, most of the system, have conventional signatures only.

## What was tested

New in this release:

- **The Wi-Fi address,** with made-up records on a computer: one without an address gets the same address each time, with a right check byte and nothing else changed; one with an address, with a wrong check byte or missing is left alone. Not yet on a Gemini that needs it. There, writing an address into the record by hand made Wi-Fi start, and turning WPA3 off made it choose WPA2.
- **The SSD2092, with v2.5.0's packages, on Barry's Gemini, a 4G model:** the picture is right on more than four starts, touch follows one and two fingers, and both came back after the lid was closed and opened with the charger in. The screen seems to stay lit under the closed lid then, and touch started itself again once after that. Not yet tried: sleep on battery.

[v2.5.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.5.0), [v2.4.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.1) and [v2.4.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.4.0) say how their changes were tested.

Apart from copying the Bluetooth record, the installer has not changed since [v2.3.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.0), whose notes say how it was tested. It was not run again on a Gemini with these packages. [v2.3.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.1) says how its changes were tested.

A start from `boot3` has worked on one real Gemini, a 4G model with an SSD2092, with an earlier release.

Before v2.1.0, whose installer differs only in the names of the files it uses:

- On the author's Gemini, a Wi-Fi model: the installer from Gemian, the first start with its pages, the desktop, and Gemian again after it, with the right date. It was a trial build of v2.1.0, signed with trial keys and from before the choice of boot partition; its card needed one correction by hand, which the installer now makes itself.
- On a copy of a real Gemian, in a virtual machine: the whole installation, the saving of `boot2`, and `restore`, which put it back byte for byte. The installer refused changed packages, missing signatures and a list without a valid post-quantum signature, and left `boot2` alone. The choice of boot partition, with nine combinations of what the three can hold, ran on stand-ins for them, and on the author's Gemini up to the question about erasing the card.
- In the emulated Gemini: the first start of the card that the installer made, to the desktop, also after the power was cut while the packages installed; then updates, with the same refusals, and the writing of the boot image.
- On the same Gemini: the same kernel patches and the same desktop, in daily use, from a boot image with more debugging options and a card set up by hand.

Details are in the [test record](https://github.com/ixoo/gemini-pda-experiments/tree/main/2026-12-14-gemini-installer). `restore` has run on one real Gemini, after v2.1.0. Beyond the author's Gemini, one 4G model has run an earlier release's installer, and its screen showed stripes, which v2.5.0 ended. If you try it, the [testing guide](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/TESTING_GUIDE.md) says what helps most, and how to report it.

The [packages release](https://github.com/ixoo/gemini-pda-arch/releases/tag/packages) holds the packages and the sources of everything.
