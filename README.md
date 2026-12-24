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
- grey belongs to the system (not on Windows, where it can't tell).

Click a folder to go in, and press Escape to go back out. Tick things to copy their paths. `clot` never deletes anything: what to do with those paths is up to you.

It is free, it runs on your machine, and it never uses the network.

## Install

**Linux** on x86-64, with glibc 2.34 or newer (Ubuntu 22.04, Debian 12, Fedora 35 and later):

```sh
curl -fsSLO https://github.com/tyrannyme/clot/releases/latest/download/clot-linux-x86_64.tar.gz
tar -xzf clot-linux-x86_64.tar.gz
install -Dm755 clot-linux-x86_64/clot ~/.local/bin/clot
```

**Mac** with Apple silicon (not Intel), on macOS 15 or newer:

```sh
curl -fsSLO https://github.com/tyrannyme/clot/releases/latest/download/clot-macos-arm64.tar.gz
tar -xzf clot-macos-arm64.tar.gz
mkdir -p ~/.local/bin && cp clot-macos-arm64/clot ~/.local/bin/
```

If your terminal then can't find `clot`, add `export PATH="$HOME/.local/bin:$PATH"` to `~/.zshrc` and open a new one.

**Windows** 10 or 11, 64-bit, in PowerShell:

```powershell
curl.exe -fsSLO https://github.com/tyrannyme/clot/releases/latest/download/clot-windows-x86_64.zip
Expand-Archive clot-windows-x86_64.zip .
Copy-Item clot-windows-x86_64\clot.exe $env:LOCALAPPDATA\Microsoft\WindowsApps
```

The last line uses a folder where Windows already looks for programs. Any other folder on your `PATH` works too.

`clot` isn't signed, so your system can't tell who made it. The commands above normally run without a warning. If you download it with a browser instead, macOS and Windows may block it. To allow it, run one of these on the unpacked program:

- Mac: `xattr -d com.apple.quarantine clot`
- Windows: `Unblock-File clot.exe`

Windows' Smart App Control, if you have it on, can block unsigned programs either way. Each [release](https://github.com/tyrannyme/clot/releases) has a `checksums.txt` to check your download against.

It has mapped whole disks on Linux and Windows 11 machines people use. On a Mac it has only mapped a fresh one.

## Use

| Command | Does |
|---|---|
| `clot` | maps the whole disk |
| `clot ~/Videos` | maps one folder |
| `clot --no-open` | writes the page without opening it |

The page is `.cache/clot/map.html` in your home folder, and each scan replaces it. It lists the names of your files, so think before you share it.

It scans on all your cores. On a 4-core machine, 1.8 million files took 3 seconds the first time and 1 second after that. `du` took 25 seconds and 3. Windows is slower, because it has to open each file to learn its size: on a PC with a slow drive, 3.2 million files took 75 seconds.

## What it counts

- **Space on the disk**, not the length of the files. On a test folder the total was exactly what `du` says.
- **One disk.** It stays on the disk it starts on, and counts a file with several hard links once. On Windows, `clot` alone maps the disk Windows is on; `clot D:/` maps another.
- **What you can read.** It leaves out folders only root can read, and says how many. To count those too, run `sudo ~/.local/bin/clot --no-open`. That page goes in root's home folder, and only root can open it. On Windows, run it from a terminal opened as administrator.
- **On a Mac,** your terminal also needs Full Disk Access, in System Settings under Privacy & Security, to count things like Mail and Photos. It works without, and may ask about some folders.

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

That works on Linux and Macs. Blood 0.0.20 has no Windows version to download, so `clot.exe` starts on Linux and is finished on Windows: see [CONTRIBUTING.md](CONTRIBUTING.md#windows).

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) for what fits and the checks to run. Report suspected vulnerabilities as [SECURITY.md](SECURITY.md) describes, not in a public issue.

## Licence

[MIT](LICENSE).
