import Quickshell.Widgets
import QtQuick
import qs.core
import qs.services
import qs.components

Island {
    id: isl

    readonly property var p: Media.player
    readonly property int pad: Theme.islandPad

    function fmt(s) {
        s = Math.max(0, Math.floor(s))
        return Math.floor(s / 60) + ":" + ("0" + (s % 60)).slice(-2)
    }

    align: "left"
    islandWidth: 340
    islandHeight: p ? 176 : 72
    maxHeight: 176

    // position is not pushed by MPRIS; poll once a second, only while visible
    Timer {
        interval: 1000
        repeat: true
        running: isl.open && Media.playing
        onTriggered: isl.p.positionChanged()
    }

    Reveal {
        anchors.fill: parent
        progress: isl.progress
        visible: !isl.p

        Text {
            anchors.centerIn: parent
            text: "Nothing playing"
            color: Theme.textDim
            font.family: Theme.font
            font.pixelSize: Theme.fontBase
        }
    }

    Item {
        anchors.fill: parent
        visible: !!isl.p

        // ---- cover + track ----
        Reveal {
            anchors.fill: parent
            progress: isl.progress
            stage: 0

            ClippingRectangle {
                id: cover
                x: isl.pad
                y: isl.pad
                width: 64
                height: 64
                radius: 8
                color: Theme.raised

                Text {
                    anchors.centerIn: parent
                    text: Icons.musicNote
                    color: Theme.textFaint
                    font.family: Theme.mono
                    font.pixelSize: 26
                }
                Image {
                    anchors.fill: parent
                    source: isl.p ? isl.p.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Column {
                x: cover.x + cover.width + 14
                y: isl.pad + 4
                width: parent.width - x - isl.pad
                spacing: 3

                FadeText {
                    width: parent.width
                    source: Media.title
                    font.pixelSize: Theme.fontLarge
                    font.weight: Font.Medium
                }
                FadeText {
                    width: parent.width
                    source: Media.artist
                    color: Theme.textDim
                }
                Text {
                    width: parent.width
                    text: isl.p ? isl.p.identity : ""
                    color: Theme.textFaint
                    elide: Text.ElideRight
                    font.family: Theme.font
                    font.pixelSize: Theme.fontSmall
                }
            }
        }

        // ---- progress ----
        Reveal {
            anchors.fill: parent
            progress: isl.progress
            stage: 1

            Slider {
                x: isl.pad
                y: 92
                width: parent.width - isl.pad * 2
                fill: Theme.accent
                enabled: !!isl.p && isl.p.canSeek && isl.p.lengthSupported
                value: isl.p && isl.p.lengthSupported && isl.p.length > 0
                       ? isl.p.position / isl.p.length : 0
                onMoved: v => { if (enabled) isl.p.position = v * isl.p.length }
            }

            Text {
                x: isl.pad
                y: 112
                text: isl.p ? isl.fmt(isl.p.position) : ""
                color: Theme.textDim
                font.family: Theme.mono
                font.pixelSize: Theme.fontSmall
            }
            Text {
                x: parent.width - width - isl.pad
                y: 112
                text: isl.p && isl.p.lengthSupported ? isl.fmt(isl.p.length) : ""
                color: Theme.textDim
                font.family: Theme.mono
                font.pixelSize: Theme.fontSmall
            }
        }

        // ---- controls ----
        Reveal {
            anchors.fill: parent
            progress: isl.progress
            stage: 2

            Row {
                x: isl.pad - 6
                y: 132
                spacing: 2

                IconButton {
                    glyph: Icons.previous
                    size: 20
                    opacity: isl.p && isl.p.canGoPrevious ? 1 : 0.35
                    onClicked: if (isl.p && isl.p.canGoPrevious) isl.p.previous()
                }
                IconButton {
                    glyph: Media.playing ? Icons.pause : Icons.play
                    size: 24
                    opacity: isl.p && isl.p.canTogglePlaying ? 1 : 0.35
                    onClicked: if (isl.p && isl.p.canTogglePlaying) isl.p.togglePlaying()
                }
                IconButton {
                    glyph: Icons.next
                    size: 20
                    opacity: isl.p && isl.p.canGoNext ? 1 : 0.35
                    onClicked: if (isl.p && isl.p.canGoNext) isl.p.next()
                }
            }

            // player's own volume (only when the app exposes it)
            Row {
                visible: !!isl.p && isl.p.volumeSupported
                x: parent.width - width - isl.pad
                y: 136
                width: 120
                spacing: 8

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Icons.volumeMedium
                    color: Theme.textDim
                    font.family: Theme.mono
                    font.pixelSize: Theme.iconSize
                }
                Slider {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 24
                    value: isl.p && isl.p.volumeSupported ? isl.p.volume : 0
                    onMoved: v => { if (isl.p && isl.p.volumeSupported) isl.p.volume = v }
                }
            }
        }
    }
}
