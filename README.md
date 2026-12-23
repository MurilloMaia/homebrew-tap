# Homebrew tap for ClipCraft

[ClipCraft](https://github.com/MurilloMaia/clipcraft) is a private, keyboard-first clipboard manager.

```sh
brew install --cask murillomaia/tap/clipcraft
```

This installs the app in `/Applications` and the command line `clipcraft-cli` on your `PATH`.
ClipCraft updates itself, so `brew upgrade` leaves it alone unless you pass `--greedy`.

`brew uninstall --cask clipcraft` removes the app. `brew uninstall --zap --cask clipcraft` also
deletes ClipCraft's data folder (your clipboard history, snippets and settings) and its login item.
Secrets stay in the macOS keychain until you delete them there.

## How the cask stays current

`.github/workflows/update.yml` runs once a day. It reads ClipCraft's latest release and checks the
release's `SHA256SUMS.txt` against its minisign signature, using the keys built into ClipCraft's
own updater. Only then does it take the `.dmg`'s checksum from that file and audit the cask before
committing it. It uses only this repository's token.

Problems with ClipCraft itself go to [its issues](https://github.com/MurilloMaia/clipcraft/issues).

Licence: MIT ([LICENSE](LICENSE)).
