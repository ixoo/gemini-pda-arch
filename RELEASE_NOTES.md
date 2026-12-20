Arch Linux ARM on a microSD card for the Gemini PDA, with a mainline Linux 7.3.8 kernel and a Wayland desktop. Your Gemian stays as it is.

**Already installed?** Run `sudo pacman -Syu`. It writes the new kernel too. When it says so, switch off and start again with the keys it shows.

## New

- **Wi-Fi answers much faster while you use it.** The Wi-Fi chip dozes when the driver leaves it alone, and the driver did so too soon, so replies waited inside it for about a third of a second, and SSH felt slow for it. The driver now keeps the chip awake until the link has been quiet for a second. After a longer pause, the first reply can still take about a second: on a quiet link the driver looks for new data only once a second, to save battery.
- **Unplugging always switches to the battery settings.** With a full battery, the Gemini could miss that the cable was gone: it kept the settings for the charger, at full speed, and never went to sleep by itself.
- **Umbriel 1.1.0 and Noctalia 5.8.0,** the desktop, as in Arch Linux ARM. Notifications now show above a fullscreen window. `pacman` now refuses an update that would leave the desktop without a library it needs.
- **`~/AGENTS.md`, for AI agents** you run on the Gemini: what the device is, its `gemini` command, and what must never be written. No agent is included. Remove the link if you don't want it; it stays removed.

What else is recent is in the notes of [v2.3.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.0), with the new `gemini` command, whose two commands replace older names, and [v2.2.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.2.0), in which kernel updates write themselves.

> **This is unfinished software. You use it at your own risk.** It can lose your data, stop working or damage your device, and it comes with no warranty and no promise of support. Back up your Gemini first. Don't rely on it for calls, alarms or anything important.

**[How to install it](https://github.com/ixoo/gemini-pda-arch#install-it).** You need a Gemini with Gemian, a microSD card of 8 GB or more, which is erased, the charger and about half an hour. To undo it, run `sudo ./gemini-install restore` in Gemian.

## What works

Display and touch, the keyboard with its Fn layer, sound, Wi-Fi, Bluetooth audio, the front camera in the browser, GPS under open sky, hardware video decoding, sleep, and updates with `pacman`. The [support matrix](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/HARDWARE_SUPPORT.md) has each one with its limits.

**Not there:** calls, SMS and mobile data, the rear camera if your model has one, WPA3 and company Wi-Fi networks, and an external display.

## Signed, with a post-quantum signature too

The installer and the package list, which holds the checksum of every package, have two signatures: Ed25519, which `pacman` checks, and ML-DSA-87, a post-quantum one. The installer and the installed system want both. [Fingerprints and how to check the installer](https://github.com/ixoo/gemini-pda-arch#signatures). Packages from Arch Linux ARM itself, most of the system, have conventional signatures only.

## What was tested

New in this release, with trial builds of it, on the author's Gemini:

- **Wi-Fi:** the driver with and without the change, loaded twice each in turn. A ping to the access point once a second took 217 to 469 ms on average before, and 29 to 52 after; to the internet, about 220 and about 30. Downloads were no slower. On a quiet link the driver woke as often as before. With the release's own kernel, on the charger and then on battery after a sleep, the Gemini's pings once a second to the access point took about 15 ms on average. With three seconds between them, about half took longer than a quarter of a second, and up to 1.1 seconds. From another computer to the Gemini, about one ping in five at once a second was as slow. With the once-a-second saving switched off, none took more than 0.16 seconds. The battery draw was not measured.
- **The charger:** three unplugs and three plugs, each with the screen, sleep and CPU settings right within two seconds.
- **The desktop:** typing, the Fn keys for brightness and sound, the launcher, the control centre, the overview, a fullscreen window, and a 1080p video decoded in hardware, which dropped up to 27 frames in its first seconds and none after. With the release's own kernel, on battery, it went to sleep by itself after ten minutes, woke at a key, and had Wi-Fi again in about three seconds. Not tried: the lid, sound by ear, Bluetooth devices, and video in the browser.
- **The update:** this release's packages, installed from files on a Gemini with v2.3.0's kernel. `pacman` wrote the new boot image to `boot2`, read it back the same, and the Gemini started with it.
- **`AGENTS.md`:** that the link appears once and stays removed. No agent has been tried with it.

The installer has not changed since [v2.3.0](https://github.com/ixoo/gemini-pda-arch/releases/tag/v2.3.0), whose notes say how it was tested. It was not run again with these packages.

`boot3` is untried on a real Gemini.

Before v2.1.0, whose installer differs only in the names of the files it uses:

- On the author's Gemini, a Wi-Fi model: the installer from Gemian, the first start with its pages, the desktop, and Gemian again after it, with the right date. It was a trial build of v2.1.0, signed with trial keys and from before the choice of boot partition; its card needed one correction by hand, which the installer now makes itself.
- On a copy of a real Gemian, in a virtual machine: the whole installation, the saving of `boot2`, and `restore`, which put it back byte for byte. The installer refused changed packages, missing signatures and a list without a valid post-quantum signature, and left `boot2` alone. The choice of boot partition, with nine combinations of what the three can hold, ran on stand-ins for them, and on the author's Gemini up to the question about erasing the card.
- In the emulated Gemini: the first start of the card that the installer made, to the desktop, also after the power was cut while the packages installed; then updates, with the same refusals, and the writing of the boot image.
- On the same Gemini: the same kernel patches and the same desktop, in daily use, from a boot image with more debugging options and a card set up by hand.

Details are in the [test record](https://github.com/ixoo/gemini-pda-experiments/tree/main/2026-12-14-gemini-installer). `restore` has run on one real Gemini, after v2.1.0. Never tested on the 4G model, or on any other unit. If you try it, the [testing guide](https://github.com/ixoo/gemini-pda-mainline/blob/main/docs/TESTING_GUIDE.md) says what helps most, and how to report it.

The [packages release](https://github.com/ixoo/gemini-pda-arch/releases/tag/packages) holds the packages and the sources of everything.
