import QtQuick
import qs.core
import qs.services
import qs.components

// Player capsule. Width follows the title but is clamped to `maxWidth`,
// so a long title can never push other bar items around.
Capsule {
    id: root

    property real maxWidth: Config.mediaMaxWidth

    readonly property real textMax:
        Math.max(0, maxWidth - Theme.capsulePadX * 2 - bars.width - row.spacing)
    readonly property real titleWidth:
        Math.min(title.implicitWidth, artist.text === "" ? textMax : textMax * 0.64)
    readonly property real artistWidth:
        Math.min(artist.implicitWidth, Math.max(0, textMax - titleWidth - textRow.spacing))

    width: Theme.capsulePadX * 2 + bars.width + row.spacing
           + titleWidth + (artistWidth > 0 ? textRow.spacing + artistWidth : 0)

    opacity: Media.hasPlayer ? 1 : 0
    visible: opacity > 0.01

    Behavior on width { NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: Theme.durBase } }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: Theme.capsulePadX
        spacing: 8

        Bars {
            id: bars
            anchors.verticalCenter: parent.verticalCenter
            running: Media.playing
            color: Media.playing ? Theme.accent : Theme.textDim
        }

        Row {
            id: textRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            FadeText {
                id: title
                source: Media.title
                width: root.titleWidth
                font.weight: Font.Medium
            }
            FadeText {
                id: artist
                source: Media.artist
                width: root.artistWidth
                color: Theme.textDim
            }
        }
    }
}
