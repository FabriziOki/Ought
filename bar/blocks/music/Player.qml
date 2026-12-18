pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Player shown by the music block and popout
Singleton {
    // Visualizer in the popout, right-click the music block
    property bool showCava: false

    readonly property var active: {
        const players = Mpris.players.values
        if (players.length === 0) return null

        const name = p => p.identity.toLowerCase()
        const isSpotify = p => name(p).includes("spotify")
        const isZen = p => name(p).includes("zen") || name(p).includes("firefox")
        const playing = p => p.playbackState === MprisPlaybackState.Playing

        // Playing first, then paused: Spotify, Zen, any
        return players.find(p => playing(p) && isSpotify(p))
            ?? players.find(p => playing(p) && isZen(p))
            ?? players.find(playing)
            ?? players.find(isSpotify)
            ?? players.find(isZen)
            ?? players[0]
    }
}
