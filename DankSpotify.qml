import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.Services

QtObject {
    id: root

    property var pluginService: null
    property string pluginId: "dankSpotify"
    property string trigger: "~"
    property string playerName: "ncspot"
    property string terminal: "foot"

    // The configured player as the shell already tracks it over D-Bus, or null.
    readonly property var player: _findPlayer(MprisController.availablePlayers, playerName)

    signal itemsChanged

    Component.onCompleted: {
        if (!pluginService)
            return;
        trigger = pluginService.loadPluginData(pluginId, "trigger", "~");
        playerName = pluginService.loadPluginData(pluginId, "playerName", "ncspot");
        terminal = pluginService.loadPluginData(pluginId, "terminal", "foot");
    }

    onPlayerChanged: _notifyLauncher()

    // An open launcher refreshes only on PluginService.requestLauncherUpdate.
    function _notifyLauncher() {
        itemsChanged();
        if (pluginService && typeof pluginService.requestLauncherUpdate === "function")
            pluginService.requestLauncherUpdate(pluginId);
    }

    property Connections playerConnections: Connections {
        target: root.player

        function onTrackTitleChanged() {
            root._notifyLauncher();
        }
        function onTrackArtistChanged() {
            root._notifyLauncher();
        }
        function onPlaybackStateChanged() {
            root._notifyLauncher();
        }
    }

    // MPRIS bus names are the player name, optionally followed by an instance
    // suffix that changes on restart (ncspot.instance1234). An exact name wins,
    // so "spotify" picks spotifyd only when no spotify player is running.
    function _findPlayer(players, name) {
        var prefix = "org.mpris.MediaPlayer2.";
        var wanted = (name || "").trim();
        if (!wanted)
            return null;
        var partial = null;
        for (var i = 0; i < players.length; i++) {
            var busName = players[i].dbusName || "";
            if (busName.indexOf(prefix) !== 0)
                continue;
            var candidate = busName.substring(prefix.length);
            if (candidate === wanted || candidate.indexOf(wanted + ".") === 0)
                return players[i];
            if (!partial && candidate.indexOf(wanted) === 0)
                partial = players[i];
        }
        return partial;
    }

    function _statusText() {
        if (player.playbackState === MprisPlaybackState.Playing)
            return "Playing";
        if (player.playbackState === MprisPlaybackState.Paused)
            return "Paused";
        return "Stopped";
    }

    function getItems(query) {
        var results = [];

        if (query && query.trim().length > 0) {
            var searchQuery = query.trim();
            results.push({
                name: "Search: " + searchQuery,
                icon: "material:search",
                comment: "Open " + playerName + " and search",
                action: "search:" + searchQuery,
                categories: ["Spotify"],
                _preScored: 1000
            });
        }

        // Current playback info
        if (player && player.trackTitle) {
            var statusIcon = player.isPlaying ? "material:pause_circle" : "material:play_circle";
            var trackDisplay = player.trackTitle + (player.trackArtist ? " - " + player.trackArtist : "");
            results.push({
                name: trackDisplay,
                icon: statusIcon,
                comment: _statusText(),
                action: "toggle:",
                categories: ["Spotify"],
                _preScored: 1000
            });
        }

        // Playback controls
        results.push({
            name: "Play / Pause",
            icon: "material:play_pause",
            comment: "Toggle playback",
            action: "toggle:",
            categories: ["Spotify"],
            _preScored: 1000
        });
        results.push({
            name: "Next Track",
            icon: "material:skip_next",
            comment: "Skip to next",
            action: "next:",
            categories: ["Spotify"],
            _preScored: 1000
        });
        results.push({
            name: "Previous Track",
            icon: "material:skip_previous",
            comment: "Go to previous",
            action: "prev:",
            categories: ["Spotify"],
            _preScored: 1000
        });
        results.push({
            name: "Open " + playerName,
            icon: "material:open_in_new",
            comment: "Launch in terminal",
            action: "launch:",
            categories: ["Spotify"],
            _preScored: 1000
        });

        return results;
    }

    function executeItem(item) {
        if (!item?.action)
            return;
        var colonIdx = item.action.indexOf(":");
        if (colonIdx === -1)
            return;
        var actionType = item.action.substring(0, colonIdx);
        var actionData = item.action.substring(colonIdx + 1);

        switch (actionType) {
        case "toggle":
            if (player?.canTogglePlaying)
                player.togglePlaying();
            break;
        case "next":
            if (player?.canGoNext)
                player.next();
            break;
        case "prev":
            if (player?.canGoPrevious)
                player.previous();
            break;
        case "launch":
            Quickshell.execDetached([terminal, playerName]);
            break;
        case "search":
            launchAndSearch(actionData);
            break;
        }
    }

    function launchAndSearch(query) {
        // Launch ncspot in terminal, wait briefly, then type the search.
        // wtype types into whichever window has focus by then; the settings
        // page and README tell the user so.
        Quickshell.execDetached([terminal, playerName]);

        // Use a delayed wtype sequence to search
        // F2 opens global search in ncspot, then type query and press Enter
        searchTimer.searchQuery = query;
        searchTimer.start();
    }

    property Timer searchTimer: Timer {
        property string searchQuery: ""
        interval: 800
        repeat: false
        onTriggered: {
            Quickshell.execDetached(["wtype", "-k", "F2"]);
            typeTimer.searchQuery = searchQuery;
            typeTimer.start();
        }
    }

    property Timer typeTimer: Timer {
        property string searchQuery: ""
        interval: 200
        repeat: false
        onTriggered: {
            Quickshell.execDetached(["wtype", "-s", "10", searchQuery]);
            enterTimer.start();
        }
    }

    property Timer enterTimer: Timer {
        interval: 200
        repeat: false
        onTriggered: {
            Quickshell.execDetached(["wtype", "-M", "shift", "-P", "enter", "-m", "shift"]);
        }
    }

    onTriggerChanged: {
        if (!pluginService)
            return;
        pluginService.savePluginData(pluginId, "trigger", trigger);
    }

    onPlayerNameChanged: {
        if (!pluginService)
            return;
        pluginService.savePluginData(pluginId, "playerName", playerName);
    }

    onTerminalChanged: {
        if (!pluginService)
            return;
        pluginService.savePluginData(pluginId, "terminal", terminal);
    }
}
