# Migrating

What changed name, and what to do about it. The newest change comes first.

## The `gemini` command: gemini-base 96 and gemini-boot 7.3.8-7

The Gemini's own commands are now under one name, `gemini GROUP VERB`, so that people and agents find them
in one place. `gemini help` lists them; `gemini help --json` gives the same list as data. The old names are
gone, with no aliases.

| Before | Now |
| --- | --- |
| `sudo gemini-boot [boot2\|boot3]` | `sudo gemini boot write [boot2\|boot3]` |
| `sudo gemini-battery-calibrate` | `sudo gemini battery calibrate` |
| `/usr/bin/flash-boot2` | `/usr/lib/gemini/flash-boot`, an internal helper that `gemini boot write` and the installer run |

### On a Gemini that runs this system

1. Update as usual: `sudo pacman -Syu`. Both packages come in the same update. Nothing in `/etc` or your home
   changes: no file there named the old commands.
2. If you wrote the old names somewhere yourself, such as in a script, an alias or a note, change them as the
   table says. This finds them in your home:

   ```sh
   grep -rnE 'gemini-boot|gemini-battery-calibrate|flash-boot2' ~ 2>/dev/null
   ```

3. A kernel that the update could not write is still announced at each login, now as
   `sudo gemini boot write`. The update's own pacman hook writes the image as before.

Check the update with `gemini help`, which should list `gemini boot write` and `gemini battery calibrate`.

### Going back to the previous kernel from Gemian

The [README's steps](README.md#install-it) now run `/mnt/arch/usr/lib/gemini/flash-boot`. A card that has not
had this update yet has the old file: use `/mnt/arch/usr/bin/flash-boot2` there, with the same arguments.

### The installer

An installer from before this change looks for `usr/bin/flash-boot2` in the gemini-boot package, which no
longer has it. It then stops before the boot partition is written, and changes nothing on the Gemini's own
storage; the card it made is incomplete. Download the latest installer and run it again; the steps are the
same.

`sudo ./gemini-install restore` with an older installer still works: it uses the copy of the helper that came
with it.

### For whoever builds the packages

- The repository's files are `packages/gemini-boot/boot-write`, `packages/gemini-boot/flash-boot` and
  `packages/gemini-base/battery-calibrate`. `card/sign-release.sh` puts `flash-boot` in the installer.
- A new command is a file in `/usr/lib/gemini/cmd`, named `GROUP-VERB`, with two header lines that
  `gemini help` reads:

  ```sh
  # gemini-summary: One line: what it does
  # gemini-usage: sudo gemini group verb [ARGUMENTS]
  ```

  A group is lowercase letters and digits; a verb may also have hyphens. A command that needs root says
  `sudo` in its usage and refuses without it.
- The station's RAM root has `bin/flash-boot` in place of `bin/flash-boot2`.
- Publish gemini-base and gemini-boot in the same release. gemini-boot doesn't depend on gemini-base, because
  the build installs dependencies from Arch Linux ARM, which doesn't have it.
