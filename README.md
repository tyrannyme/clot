<p align="center"><img alt="clot" src=".github/banner.png" width="1280"></p>

# clot

Draws a map of what fills your disk.

<p align="center">
  <a href="https://github.com/tyrannyme/clot/actions/workflows/ci.yml"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/github/tyrannyme/clot/ci.svg?variant=outline&amp;size=sm&amp;font=geist&amp;mode=dark"><img alt="CI status" src="https://shieldcn.dev/github/tyrannyme/clot/ci.svg?variant=outline&amp;size=sm&amp;font=geist&amp;mode=light"></picture></a>
  <a href="https://blood-lang.org"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/written%20in-Blood-F81D3B.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=dark"><img alt="Written in Blood" src="https://shieldcn.dev/badge/written%20in-Blood-F81D3B.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=light"></picture></a>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: dark)" srcset="https://shieldcn.dev/badge/license-MIT-71717A.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=dark"><img alt="MIT license" src="https://shieldcn.dev/badge/license-MIT-71717A.svg?variant=secondary&amp;size=sm&amp;font=geist&amp;mode=light"></picture></a>
</p>

<p align="center"><img alt="A map of an invented disk: boxes sized by the space they take and coloured by age, next to a list of folders that can be rebuilt" src=".github/screenshot.png" width="1280"></p>

`clot` scans a folder, writes one web page, and opens it. On the map:

- a bigger box takes more space;
- a brighter red has gone longer without a change;
- a white outline means it can probably be built or downloaded again;
- grey belongs to the system.

Click a folder to go in, and press Escape to go back out. Tick things to copy their paths. `clot` never deletes anything: what to do with those paths is up to you.

It is free, it runs on your machine, and it never uses the network.

## Install

For Linux on x86-64, with glibc 2.34 or newer (Ubuntu 22.04, Debian 12, Fedora 35 and later):

```sh
curl -fsSLO https://github.com/tyrannyme/clot/releases/latest/download/clot-linux-x86_64.tar.gz
tar -xzf clot-linux-x86_64.tar.gz
install -Dm755 clot-linux-x86_64/clot ~/.local/bin/clot
```

Each [release](https://github.com/tyrannyme/clot/releases) also has a `checksums.txt`. It uses `df` for the free space and `xdg-open` to open the page. It has only been used on Linux, on btrfs.

## Use

| Command | Does |
|---|---|
| `clot` | maps the whole disk |
| `clot ~/Videos` | maps one folder |
| `clot --no-open` | writes the page without opening it |

The page is `~/.cache/clot/map.html`, and each scan replaces it. It lists the names of your files, so think before you share it.

It scans on all your cores. On one machine, 8.3 million files took between 5 and 27 seconds, depending on how much was already cached.

## What it counts

- **Space on the disk**, not the length of the files. On a test folder the total was exactly what `du` says.
- **One disk.** It stays on the disk it starts on, and counts a file with several hard links once.
- **What you can read.** It leaves out folders only root can read, and says how many. To count those too, run `sudo ~/.local/bin/clot --no-open`. That page goes in root's home folder, and only root can open it.

Deleting something can free less than the map shows, if it is compressed or shares its space with a copy.

**Look before you delete.** The white outline is a hint, not a promise. It means a folder has a `CACHEDIR.TAG` or `.rustc_info.json` file inside, or is called `node_modules`, `.cache` or `__pycache__`.

## Build it yourself

It is written in [Blood](https://blood-lang.org), a language in early pre-alpha. You need Blood 0.0.20 and Clang 16 or newer.

```sh
git clone https://github.com/tyrannyme/clot.git
cd clot
blood test
blood build --release -o clot
```

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) for what fits and the checks to run. Report suspected vulnerabilities as [SECURITY.md](SECURITY.md) describes, not in a public issue.

## Licence

[MIT](LICENSE).
