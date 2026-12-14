import Quickshell.Widgets
import Quickshell.Services.Notifications
import QtQuick
import qs.core
import qs.services
import qs.components

// Volume + Do Not Disturb + notification list: one island.
Island {
    id: isl

    readonly property int pad: Theme.islandPad
    readonly property int headTop: 52          // y of the header row
    readonly property int listTop: 92          // y of the list
    readonly property int listMax: 300
    readonly property int emptyHeight: 84
    readonly property real listHeight:
        Notifs.count > 0 ? Math.min(list.contentHeight, listMax) : emptyHeight

    property real now: Date.now()

    align: "right"
    islandWidth: 340
    islandHeight: listTop + listHeight + 8
    maxHeight: listTop + listMax + 8

    onOpenChanged: if (open) now = Date.now()

    Timer {
        interval: 20000
        repeat: true
        running: isl.open
        onTriggered: isl.now = Date.now()
    }

    // ---------- volume ----------
    Reveal {
        anchors.fill: parent
        progress: isl.progress
        stage: 0

        Item {
            x: 10
            y: 10
            width: parent.width - 20
            height: 32

            IconButton {
                id: muteBtn
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                glyph: Audio.icon
                color: Audio.muted ? Theme.textDim : Theme.text
                onClicked: Audio.toggleMute()
            }
            Slider {
                anchors.left: muteBtn.right
                anchors.leftMargin: 6
                anchors.right: pct.left
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                enabled: Audio.ready
                value: Audio.muted ? 0 : Audio.volume
                onMoved: v => Audio.setVolume(v)
            }
            Text {
                id: pct
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 34
                horizontalAlignment: Text.AlignRight
                text: Math.round((Audio.muted ? 0 : Audio.volume) * 100)
                color: Theme.textDim
                font.family: Theme.mono
                font.pixelSize: 12
            }
        }

        Rectangle { y: isl.headTop - 1; width: parent.width; height: 1; color: Theme.border }
    }

    // ---------- header ----------
    Reveal {
        anchors.fill: parent
        progress: isl.progress
        stage: 1

        Text {
            x: isl.pad
            y: isl.headTop + 14
            text: "Notifications"
            color: Theme.textDim
            font.family: Theme.font
            font.pixelSize: Theme.fontSmall
            font.letterSpacing: 0.8
            font.capitalization: Font.AllUppercase
        }

        Row {
            x: parent.width - width - isl.pad
            y: isl.headTop + 11
            spacing: 16

            Row {
                spacing: 8
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Do not disturb"
                    color: Notifs.dnd ? Theme.text : Theme.textDim
                    font.family: Theme.font
                    font.pixelSize: 12
                    Behavior on color { ColorAnimation { duration: Theme.durFast } }
                }
                Toggle {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: Notifs.dnd
                    onToggled: Notifs.dnd = !Notifs.dnd
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Clear"
                color: clearMa.containsMouse ? Theme.text : Theme.textDim
                opacity: Notifs.count > 0 ? 1 : 0.4
                font.family: Theme.font
                font.pixelSize: 12
                Behavior on color { ColorAnimation { duration: Theme.durFast } }
                MouseArea {
                    id: clearMa
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    onClicked: Notifs.clear()
                }
            }
        }
    }

    // ---------- empty state + list ----------
    Reveal {
        anchors.fill: parent
        progress: isl.progress
        stage: 2

        Text {
            x: 0
            y: isl.listTop
            width: parent.width
            height: isl.emptyHeight
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "No notifications"
            color: Theme.textFaint
            font.family: Theme.font
            font.pixelSize: Theme.fontBase
            opacity: Notifs.count === 0 ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durBase } }
        }

        // ---------- list (newest on top) ----------
        ListView {
            id: list
            y: isl.listTop
            width: parent.width
            height: Notifs.count > 0 ? Math.min(contentHeight, isl.listMax) : 0
            clip: true
            spacing: 0
            boundsBehavior: Flickable.StopAtBounds
            verticalLayoutDirection: ListView.BottomToTop
            model: Notifs.list

            add: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durBase }
            }
            remove: Transition {
                ParallelAnimation {
                    NumberAnimation { property: "opacity"; to: 0; duration: 160 }
                    NumberAnimation { property: "x"; to: 48; duration: 180; easing.type: Easing.InCubic }
                }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: Theme.durBase; easing.type: Easing.OutCubic }
            }

            delegate: Item {
                id: row
                required property var modelData

                readonly property string iconSrc: Notifs.iconFor(modelData)
                readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                readonly property int textX: pad + 28 + 12

                width: ListView.view.width
                height: Math.max(textCol.implicitHeight, 28) + 24

                HoverHandler { id: hh }

                Rectangle {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    radius: 8
                    color: Theme.hover
                    opacity: hh.hovered ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                }

                Rectangle {
                    visible: row.critical
                    x: 0
                    y: 10
                    width: 2
                    height: parent.height - 20
                    color: Theme.danger
                }

                ClippingRectangle {
                    x: isl.pad
                    y: 12
                    width: 28
                    height: 28
                    radius: 7
                    color: Theme.raised

                    Text {
                        anchors.centerIn: parent
                        visible: row.iconSrc === ""
                        text: row.modelData.appName ? row.modelData.appName.charAt(0).toUpperCase() : "?"
                        color: Theme.textDim
                        font.family: Theme.font
                        font.pixelSize: Theme.fontBase
                        font.weight: Font.Medium
                    }
                    Image {
                        anchors.fill: parent
                        visible: row.iconSrc !== ""
                        source: row.iconSrc
                        sourceSize: Qt.size(56, 56)
                        fillMode: Image.PreserveAspectFit
                        asynchronous: true
                    }
                }

                Column {
                    id: textCol
                    x: row.textX
                    y: 12
                    width: parent.width - x - isl.pad - 34
                    spacing: 2

                    Text {
                        width: parent.width
                        text: row.modelData.appName
                        color: Theme.textDim
                        elide: Text.ElideRight
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSmall
                    }
                    Text {
                        width: parent.width
                        text: row.modelData.summary
                        color: Theme.text
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        font.family: Theme.font
                        font.pixelSize: Theme.fontBase
                        font.weight: Font.Medium
                    }
                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: row.modelData.body
                        color: Theme.textDim
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        font.family: Theme.font
                        font.pixelSize: 12
                    }
                }

                // time, swapped for a close button on hover
                Item {
                    x: parent.width - isl.pad - 28 + 6
                    y: 6
                    width: 28
                    height: 28

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: Notifs.ago(Notifs.timeOf(row.modelData), isl.now)
                        color: Theme.textFaint
                        font.family: Theme.mono
                        font.pixelSize: Theme.fontSmall
                        opacity: hh.hovered ? 0 : 1
                        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                    }
                    IconButton {
                        anchors.fill: parent
                        glyph: Icons.close
                        size: 14
                        opacity: hh.hovered ? 1 : 0
                        enabled: hh.hovered
                        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
                        onClicked: row.modelData.dismiss()
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    x: isl.pad
                    width: parent.width - isl.pad * 2
                    height: 1
                    color: Theme.border
                }
            }
        }
    }
}
