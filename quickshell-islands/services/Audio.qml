pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import qs.core

// Default PipeWire sink volume / mute. Writes go straight to the real sink.
Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: !!sink && !!sink.audio
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false
    readonly property string icon: Icons.volume(volume, muted)

    function setVolume(v) {
        if (!ready) return
        const clamped = Math.max(0, Math.min(1, v))
        if (clamped > 0 && sink.audio.muted)
            sink.audio.muted = false
        sink.audio.volume = clamped
    }

    function toggleMute() {
        if (ready) sink.audio.muted = !sink.audio.muted
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }
}
