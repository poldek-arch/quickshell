import Quickshell.Widgets
import QtQuick
import qs.core
import qs.services
import qs.components

// Transient banner for a new notification. It grows out of the bell like the
// notification island does, and a click opens the full list.
Island {
    id: isl

    property string screenName

    align: "right"
    islandWidth: 340
    islandHeight: 68

    Reveal {
        anchors.fill: parent
        progress: isl.progress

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

            FadeText {
                width: parent.width
                source: Notifs.toast.app
                color: Theme.textDim
                font.pixelSize: Theme.fontSmall
            }
            FadeText {
                width: parent.width
                source: Notifs.toast.summary
                font.weight: Font.Medium
            }
            FadeText {
                width: parent.width
                visible: source !== ""
                source: Notifs.toast.body
                color: Theme.textDim
                font.pixelSize: 12
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Ui.toggle("notifications", isl.screenName)
    }
}
