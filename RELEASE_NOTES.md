Arch Linux ARM v2.6.1 fixes Wi-Fi association on the Gemini PDA. The MediaTek driver now accepts the Operating Channel Validation capability that some access points, including phone hotspots, advertise. This release updates the Gemini kernel and boot image. [Kernel fix](https://github.com/ixoo/gemini-pda-linux/pull/4)

If you already run Arch Linux ARM on a Gemini, run `sudo pacman -Syu` and restart to load the new kernel. For a fresh installation, follow the [installation guide](https://github.com/ixoo/gemini-pda-arch#install-it).
