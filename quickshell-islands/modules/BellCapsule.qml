import QtQuick
import qs.core
import qs.services
import qs.components

// The notification entry point. Rings on a new notification, shows the count,
// turns into a crossed bell under Do Not Disturb. Scrolling changes volume.
Capsule {
    id: root

    property int lastCount: Notifs.count

    width: row.implicitWidth + Theme.capsulePadX * 2
    Behavior on width { NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Text {
            id: bell
            anchors.verticalCenter: parent.verticalCenter
            text: Notifs.dnd ? Icons.bellOff : Icons.bell
            color: Notifs.dnd ? Theme.textDim : Theme.text
            font.family: Theme.mono
            font.pixelSize: Theme.iconSize
            transformOrigin: Item.Top
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.count > 0
            text: Notifs.count
            color: Theme.accent
            font.family: Theme.mono
            font.pixelSize: 12
        }
    }

    SequentialAnimation {
        id: ring
        NumberAnimation { target: bell; property: "rotation"; to: 16; duration: 70 }
        NumberAnimation { target: bell; property: "rotation"; to: -12; duration: 110 }
        NumberAnimation { target: bell; property: "rotation"; to: 7; duration: 100 }
        NumberAnimation { target: bell; property: "rotation"; to: -3; duration: 90 }
        NumberAnimation { target: bell; property: "rotation"; to: 0; duration: 80 }
    }

    Connections {
        target: Notifs
        function onCountChanged() {
            if (Notifs.count > root.lastCount && !Notifs.dnd)
                ring.restart()
            root.lastCount = Notifs.count
        }
    }

    onScrolled: wheel => Audio.setVolume(
        Audio.volume + (wheel.angleDelta.y > 0 ? 1 : -1) * Config.volumeStep)
}
