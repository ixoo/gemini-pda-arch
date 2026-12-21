Arch Linux ARM on a microSD card for the Gemini PDA, with a mainline Linux 7.3.8 kernel and a Wayland desktop. Your Gemian stays as it is.

**Already installed?** Run `sudo pacman -Syu`. It writes the new kernel too. When it says so, switch off and start again with the keys it shows.

## New

- **Installing and updating work again.** Arch Linux ARM updated a display library that the desktop and the video player were built against, so the installer stopped at its download, and `pacman -Syu` stopped too. Umbriel and mpv are built again against the new one.
- **A release can now be tried in an emulated Gemini before it is signed:** a new card, made from its packages, has to start and get to the desktop. The test takes long, so it runs only when asked, on GitHub or on any Linux computer with pacman.

Everything else is as in [v2.3.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.1), with faster Wi-Fi and the settings that follow the charger, and [v2.3.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.0), with the new `gemini` command.

> **This is unfinished software. You use it at your own risk.** It can lose your data, stop working or damage your device, and it comes with no warranty and no promise of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

**[How to install it](https://github.com/ixoo/gemini-pda-arch#install-it).** You need a Gemini with Gemian, a microSD card of 8 GB or more, which is erased, the charger and about half an hour. To undo it, run `sudo ./gemini-install restore` in Gemian.

## What works

Display and touch, the keyboard with its Fn layer, sound, Wi-Fi, Bluetooth audio, the front camera in the browser, GPS under open sky, hardware video decoding, sleep, and updates with `pacman`. The [support matrix](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md) has each one with its limits.

**Not there:** calls, SMS and mobile data, the rear camera if your model has one, WPA3 and company Wi-Fi networks, and an external display.

## Signed, with a post-quantum signature too

The installer and the package list, which holds the checksum of every package, have two signatures: Ed25519, which `pacman` checks, and ML-DSA-87, a post-quantum one. The installer and the installed system want both. [Fingerprints and how to check the installer](https://github.com/ixoo/gemini-pda-arch#signatures). Packages from Arch Linux ARM itself, most of the system, have conventional signatures only.

## What was tested

New in this release, with a trial build of it:

- **A new card, in the emulated Gemini:** made from these packages and Arch Linux ARM as the installer makes it, but without the firmware from Gemian. Its first start installed the packages and got to the desktop, with nothing unexpected in the system's log. Before the rebuild, the same test stopped at the download.
- **The update, on the author's Gemini:** Umbriel and mpv together with Arch Linux ARM's new library, in one `pacman -Syu`. The desktop started again with them, and a 1080p video played, decoded in hardware.

The installer has not changed since [v2.3.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.0), whose notes say how it was tested. It was not run again on a Gemini with these packages. [v2.3.1](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.1) says how its changes were tested.

`boot3` is untried on a real Gemini.

Before v2.1.0, whose installer differs only in the names of the files it uses:

- On the author's Gemini, a Wi-Fi model: the installer from Gemian, the first start with its pages, the desktop, and Gemian again after it, with the right date. It was a trial build of v2.1.0, signed with trial keys and from before the choice of boot partition; its card needed one correction by hand, which the installer now makes itself.
- On a copy of a real Gemian, in a virtual machine: the whole installation, the saving of `boot2`, and `restore`, which put it back byte for byte. The installer refused changed packages, missing signatures and a list without a valid post-quantum signature, and left `boot2` alone. The choice of boot partition, with nine combinations of what the three can hold, ran on stand-ins for them, and on the author's Gemini up to the question about erasing the card.
- In the emulated Gemini: the first start of the card that the installer made, to the desktop, also after the power was cut while the packages installed; then updates, with the same refusals, and the writing of the boot image.
- On the same Gemini: the same kernel patches and the same desktop, in daily use, from a boot image with more debugging options and a card set up by hand.

Details are in the [test record](https://github.com/ixoo/gemini-pda-experiments/tree/main/2026-12-14-gemini-installer). `restore` has run on one real Gemini, after v2.1.0. Never tested on the 4G model, or on any other unit. If you try it, the [testing guide](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/TESTING_GUIDE.md) says what helps most, and how to report it.

The [packages release](https://github.com/ixoo/gemini-pda-arch/releases/tag/packages) holds the packages and the sources of everything.
