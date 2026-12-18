#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
"""Compares this project's published packages with Arch Linux ARM's current ones.

Prints, as Markdown, the patched packages that have another version there, and the libraries
and packages that ours need and Arch no longer has. Nothing printed: all is well.
usage: card/arch-check.py
"""
import io
import re
import sys
import tarfile
import urllib.request

OURS = 'https://github.com/ixoo/gemini-pda-arch/releases/download/packages/gemini.db'
ARCH = 'http://mirror.archlinuxarm.org/aarch64/{0}/{0}.db'


def load(url):
    """The packages of a repository's list, by name."""
    with urllib.request.urlopen(url, timeout=120) as answer:
        data = answer.read()
    packages = {}
    with tarfile.open(fileobj=io.BytesIO(data), mode='r:gz') as tar:
        for member in tar:
            if not member.name.endswith(('/desc', '/depends')):
                continue
            fields = packages.setdefault(member.name.split('/')[0], {})
            for block in tar.extractfile(member).read().decode().strip().split('\n\n'):
                name, *values = block.split('\n')
                fields[name.strip('%')] = values
    return {fields['NAME'][0]: fields for fields in packages.values()}


def main():
    ours = load(OURS)
    arch = {}
    for repo in ('aur', 'alarm', 'extra', 'core'):
        arch.update(load(ARCH.format(repo)))
    provided = {}
    for package in [*arch.values(), *ours.values()]:
        for item in [package['NAME'][0], *package.get('PROVIDES', [])]:
            provided.setdefault(item.split('=')[0], set()).add(item)

    lines = []
    for name, package in sorted(ours.items()):
        version = package['VERSION'][0]
        theirs = arch.get(name) or arch.get(name.removesuffix('-mt6797'))
        if theirs:
            new = theirs['VERSION'][0]
            # Our release is Arch's with a number of our own after it, such as 3.1 for its 3.
            # A package under a name of our own counts its releases itself.
            same = new == re.sub(r'(-\d+)\.\d+$', r'\1', version)
            if name not in arch:
                same = new.rsplit('-', 1)[0] == version.rsplit('-', 1)[0]
            if not same:
                lines.append(f'- **{name}** is {version}; Arch Linux ARM has {new}.')
        for need in package.get('DEPENDS', []):
            base = re.split('[<>=]', need)[0]
            if base not in provided:
                lines.append(f'- **{name} {version}** needs `{need}`, which Arch Linux ARM does not have.')
            elif '.so=' in need and need not in provided[base]:
                lines.append(f'- **{name} {version}** needs `{need}`; Arch Linux ARM has '
                             f'`{", ".join(sorted(provided[base]))}`. `pacman -Syu` can stop on it.')
    print('\n'.join(lines), end='\n' if lines else '')


if __name__ == '__main__':
    sys.exit(main())
