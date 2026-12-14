pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

// The "current" MPRIS player: whichever is playing, otherwise the first one.
Singleton {
    readonly property var player: {
        const list = Mpris.players.values
        for (let i = 0; i < list.length; i++)
            if (list[i].isPlaying) return list[i]
        return list.length > 0 ? list[0] : null
    }

    readonly property bool hasPlayer: !!player
    readonly property bool playing: !!player && player.isPlaying
    readonly property string title: player ? player.trackTitle : ""
    readonly property string artist: player ? player.trackArtist : ""
}
