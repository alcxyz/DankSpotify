# DankSpotify

A launcher plugin for [Dux Shell (DMS, formerly DankMaterialShell)](https://github.com/duxlabs-dev/dux-shell) that adds Spotify playback control and search to the DMS launcher.

Requires DMS 2.0 or newer. On DMS 1.x use
[0.3.0](https://github.com/alcxyz/DankSpotify/releases/tag/v0.3.0), the last version that
supports it.

![Screenshot](docs/screenshot.png)

## Features

- Play/pause, next, and previous track controls via MPRIS
- Current track display that follows the player
- Search tracks by launching ncspot with pre-filled query
- Configurable player name, terminal emulator

## Installation

### Nix (flake)

Add as a `flake = false` input and include in your DMS plugin configuration:

```nix
inputs.dms-plugin-spotify = {
  url = "github:alcxyz/DankSpotify";
  flake = false;
};
```

```nix
programs.dank-material-shell.plugins.dankSpotify = {
  enable = true;
  src = inputs.dms-plugin-spotify;
};
```

### Manual

Copy the plugin directory to `~/.config/dms/plugins/DankSpotify/`.
For an identifiable development build, stage `dist/dev` first and copy
`dist/dev/share/dms-plugins/DankSpotify/` instead of the raw checkout.

## Usage

Activate with `~` (default trigger) in the DMS launcher, then:

- `~` — show current track and playback controls
- `~artist name` — open ncspot and search for "artist name"

Search opens the player in a terminal and types the query with `wtype` about a
second later. The keystrokes go to whichever window has focus at that moment,
so do not switch windows until the search has run. It uses ncspot's keys and
does not work with other players.

Playback controls follow the players DMS knows about. A player you have
excluded in the DMS media settings is not controlled here either.

## Requirements

- [ncspot](https://github.com/hrkfdn/ncspot) — Terminal Spotify client
- [wtype](https://github.com/atx/wtype) — Wayland keyboard input simulation

+## Development builds

The tracked manifest keeps the release version. To stage an identifiable
development package, run:

```bash
python3 scripts/package.py --output dist/dev
```

This produces a manifest version like `X.Y.Z-dev.<commit>`; a dirty checkout
adds `.dirty`. For Nix, use `pkgs.callPackage ./default.nix { revision = ...; }`.
Release packaging is guarded and requires a clean checkout at the exact
`vX.Y.Z` tag.

## License

MIT

<details>
<summary>Support</summary>

- **BTC:** `bc1pzdt3rjhnme90ev577n0cnxvlwvclf4ys84t2kfeu9rd3rqpaaafsgmxrfa`
- **ETH / ERC-20:** `0x2122c7817381B74762318b506c19600fF8B8372c`
</details>
