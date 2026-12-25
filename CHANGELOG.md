# Changelog

All notable changes to this plugin are documented here. The format follows
Keep a Changelog, and the release workflow publishes each version's section
as its GitHub release notes.

## [Unreleased]

## [0.4.0] - 2026-12-25

### Changed

- **Requires DMS 2.0 or newer.** The plugin now uses the widgets that replaced the deprecated ones ([#14](https://github.com/alcxyz/DankSpotify/pull/14) by bbedward) and its settings page does not open on DMS 1.x. If you are still on 1.x, stay on [0.3.0](https://github.com/alcxyz/DankSpotify/releases/tag/v0.3.0) and do not update the plugin: the DMS 1.x plugin manager always installs the newest version.

## [0.3.0] - 2026-12-25

### Changed

- Playback status and controls now use the media players DMS already tracks, instead of starting several shell commands every 3 seconds for as long as the shell runs. `busctl` is no longer needed, and a player excluded in the DMS media settings is no longer controlled. An open launcher now follows track and playback changes.
- The README and settings page now say that search types into the focused window, and no longer mention `playerctl`.

### Fixed

- A **Player Name** containing shell characters can no longer run commands.
- With **Player Name** set to `spotify`, a running `spotifyd` is no longer picked by mistake when both are open.

## [0.2.2] - 2026-09-20

- Updated the README's plugin screenshot.
- Added a `scripts/package.py` build helper (with Nix `default.nix` support) that stages an identifiable development package, stamping builds with a version like `X.Y.Z-dev.<commit>` (or `.dirty` for a dirty checkout) so development installs are never mistaken for a tagged release. Release packaging still requires a clean checkout at the exact `vX.Y.Z` tag.

## [0.2.1] - 2026-05-03

- Added a test suite (`test.sh`, 16 tests) covering `plugin.json` validation, plugin ID consistency, MPRIS bus name parsing, metadata extraction, and playback status parsing, giving more confidence that playback control keeps working across changes.
- Removed the separate `VERSION` file; `plugin.json` is now the single source of truth for the plugin version, read by CI, the Nix flake, and `test.sh`. This eliminates a duplicate value that was easy to forget to update when bumping versions.
- Fixed the Nix install snippet in the README, which referenced the wrong plugin attribute name (`DankSpotify` instead of `dankSpotify`), so following the documented Nix installation instructions now actually works.
- Added a collapsible "Support" section to the README with cryptocurrency donation addresses.
- Documented the dev/main release workflow and the docs-only release exception in CONTRIBUTING.

## [0.2.0] - 2026-04-22

- Fixed playback controls that silently failed when `playerctl` was not installed. The plugin now talks to Spotify over MPRIS using `busctl` (systemd) to discover the bus name and invoke playback methods directly, removing the `playerctl` dependency entirely.
- Added `_preScored` to launcher items so results integrate correctly with the DMS Scorer.

## [0.1.0] - 2026-04-22

- Initial release: a Spotify launcher plugin for DankMaterialShell, providing playback control and track search via ncspot from the DMS launcher.
- Added packaging basics: CI workflow, README, LICENSE (MIT), and CONTRIBUTING guide.
