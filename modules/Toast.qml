import Quickshell.Widgets
import QtQuick
import qs.core
import qs.services
import qs.components

// Transient banner for a new notification. Same island, smaller: it is the
// notification island's preview, not a separate surface type.
Island {
    id: isl

    property string screenName

    align: "right"
    islandWidth: 340
    islandHeight: 68

    ClippingRectangle {
        x: Theme.islandPad
        y: 20
        width: 28
        height: 28
        radius: 7
        color: Theme.raised

        Text {
            anchors.centerIn: parent
            visible: Notifs.toast.icon === ""
            text: Notifs.toast.app ? Notifs.toast.app.charAt(0).toUpperCase() : "?"
            color: Theme.textDim
            font.family: Theme.font
            font.pixelSize: Theme.fontBase
            font.weight: Font.Medium
        }
        Image {
            anchors.fill: parent
            visible: Notifs.toast.icon !== ""
            source: Notifs.toast.icon
            sourceSize: Qt.size(56, 56)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }
    }

    Column {
        x: Theme.islandPad + 28 + 12
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - Theme.islandPad
        spacing: 2

        Text {
            width: parent.width
            text: Notifs.toast.app
            color: Theme.textDim
            elide: Text.ElideRight
            font.family: Theme.font
            font.pixelSize: Theme.fontSmall
        }
        Text {
            width: parent.width
            text: Notifs.toast.summary
            color: Theme.text
            elide: Text.ElideRight
            font.family: Theme.font
            font.pixelSize: Theme.fontBase
            font.weight: Font.Medium
        }
        Text {
            width: parent.width
            visible: text !== ""
            text: Notifs.toast.body
            color: Theme.textDim
            elide: Text.ElideRight
            font.family: Theme.font
            font.pixelSize: 12
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.toggle("notifications", isl.screenName)
    }
}
