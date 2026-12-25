# ADR-003: Playback Through MprisController

**Status:** Accepted
**Date:** 2026-12-25
**Supersedes:** [ADR-001](archive/ADR-001-busctl-over-playerctl.md)
**Applies to:** `DankSpotify.qml`, `plugin.json`

## Context

The plugin found the player and read its status by running `sh`, `busctl`,
`grep` and `sed` every 3 seconds for as long as the shell ran, with the
launcher closed too. The registry review treats that as a blocker
([#13](https://github.com/alcxyz/DankSpotify/issues/13)). The configured player
name also went unquoted into a shell command.

DMS already tracks MPRIS players over D-Bus in its `MprisController` service
and exposes their metadata and controls as properties and methods.

## Decision

Read the player from `MprisController.availablePlayers`, and use its properties
and its `togglePlaying`, `next` and `previous` methods. Select it by D-Bus name:
the configured name exactly or followed by an instance suffix, else the first
name that starts with it. Update the launcher when the player reports a change.

## Alternatives Considered

- **Refresh with `busctl` only while the launcher asks for items**: removes the
  idle work but keeps the text parsing and the dependency.
- **`MprisController.activePlayer`**: follows whichever player is playing, such
  as a browser, rather than the one the user configured.

## Consequences

- No processes run for status or control, and `busctl` is not a dependency.
- Players excluded in the DMS media settings are not available to the plugin.
- The plugin depends on `availablePlayers`, which DMS has had since at least
  1.4.0, the minimum version the plugin declares.
