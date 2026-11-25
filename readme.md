# lazer-tracking

Tracking releases of https://github.com/ppy/osu, updated every hour by CI.
Packaged for Nix, based on `osu-lazer-bin` from nixpkgs, with sources overridden to latest.

```sh
nix run github:rszyma/lazer-tracking          # lazer   (stable)
nix run github:rszyma/lazer-tracking#tachyon  # tachyon (prerelease)
```

Add `--refresh` to skip Nix's 1h flake cache and get the newest commit right away.

## Why

I want to play new versions the moment it releases and not wait a few days for nixpkgs to catch up.
This repo picks up releases within an hour, so it's pretty much always up-to-date.
