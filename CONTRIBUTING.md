# Contributing to clot

`clot` does one thing: it shows what fills your disk. It should stay small.

## What fits

- Fixes, above all for sizes that don't match what `du` says.
- Other kinds of folder that can safely be built or downloaded again.
- Reports of how it runs on file systems other than btrfs.

Deleting files, using the network, and running in the background are out of scope. For anything large, open an issue first.

## Setup

You need Linux on x86-64, Clang 16 or newer, Python 3 for the smoke test, and Blood 0.0.20. `.github/install-blood.sh` installs that version of Blood with its own installer. `blood guide` explains the language.

- `scan.blood`: adds up what every folder takes.
- `main.blood`: the command, and the data the page needs.
- `page.blood`: the page itself.
- `clot_tests.blood`: the tests.

## The checks

CI runs these:

```sh
blood check
blood lint
blood test
blood build --release -o clot
.github/smoke-test.sh ./clot
```

The smoke test maps an invented folder and compares the total with `du`.

## Pull requests

Say what changed and why, and add a test when behaviour changes. **Never attach your own map.** It lists the files on your disk, so invent the folders in tests, issues and screenshots.

## Releases

Set the version in `package.blood`, commit, and push a matching tag such as `v0.1.1`. GitHub Actions builds the program and publishes it.

## Security

Do not open a public issue for a vulnerability. See [SECURITY.md](SECURITY.md).

## Licence

By contributing, you agree that your contributions are licensed under the [MIT licence](LICENSE).
