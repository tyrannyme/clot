# Contributing to clot

`clot` does one thing: it shows what fills your disk. It should stay small.

## What fits

- Fixes, above all for sizes that don't match what `du` says.
- Other kinds of folder that can safely be built or downloaded again.
- Reports of how it runs on file systems other than btrfs, above all on Macs and Windows.

Deleting files, using the network, and running in the background are out of scope. For anything large, open an issue first.

## Setup

You need Linux on x86-64 or a Mac with Apple silicon, Clang 16 or newer, Python 3 for the smoke test, and Blood 0.0.20. `.github/install-blood.sh` installs that version of Blood with its own installer. `blood guide` explains the language.

- `scan.blood`: adds up what every folder takes.
- `main.blood`: the command, and the data the page needs.
- `page.blood`: the page itself.
- `system.blood`: what differs between Linux, Macs and Windows. Keep it all there.
- `clot_tests.blood`: the tests.

## The checks

CI runs these on Linux, and all but the first two on a Mac:

```sh
blood check
blood lint
blood test
blood build --release -o clot
.github/smoke-test.sh ./clot
```

The smoke test maps an invented folder and compares the total with what `du` adds up. In CI it also maps the whole disk on Linux and the Mac, and opens the page on Windows.

### Windows

Blood 0.0.20 has no Windows version to download, so CI builds `clot.exe` in two steps. On Linux, Blood writes the program as LLVM code for Windows:

```sh
BLOOD_CPU=generic blood build --release --emit ir --target x86_64-pc-windows-msvc -o ir
```

Then on Windows, in Git Bash, with Clang and Microsoft's C++ build tools:

```sh
.github/build-windows.sh ir
.github/smoke-test.sh ./clot.exe
```

The unit tests don't run on Windows, only the smoke test.

## Pull requests

Say what changed and why, and add a test when behaviour changes. **Never attach your own map.** It lists the files on your disk, so invent the folders in tests, issues and screenshots.

## Releases

Set the version in `package.blood`, commit, and push a matching tag such as `v0.2.0`. GitHub Actions builds and tries the program on every system, then publishes it. If one of them fails, nothing is published.

## Security

Do not open a public issue for a vulnerability. See [SECURITY.md](SECURITY.md).

## Licence

By contributing, you agree that your contributions are licensed under the [MIT licence](LICENSE).
