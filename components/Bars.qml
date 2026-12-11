import QtQuick
import qs.core

// Four-bar playback indicator. Animates while `running`, settles when paused.
// Not audio-reactive: it reflects play state only, so it costs nothing at idle.
Item {
    id: root

    property bool running: false
    property color color: Theme.text

    implicitWidth: 14
    implicitHeight: 12

    Row {
        anchors.bottom: parent.bottom
        spacing: 2

        Repeater {
            model: 4

            Rectangle {
                id: bar
                required property int index

                width: 2
                height: 3
                radius: 1
                anchors.bottom: parent.bottom
                color: root.color

                SequentialAnimation {
                    running: root.running
                    loops: Animation.Infinite
                    onRunningChanged: if (running) settle.stop(); else settle.start()

                    NumberAnimation { target: bar; property: "height"; to: 12; duration: 360 + bar.index * 90; easing.type: Easing.InOutSine }
                    NumberAnimation { target: bar; property: "height"; to: 4; duration: 320 + bar.index * 70; easing.type: Easing.InOutSine }
                }

                NumberAnimation {
                    id: settle
                    target: bar
                    property: "height"
                    to: 3
                    duration: Theme.durBase
                    easing.type: Easing.OutCubic
                }
            }
        }
    }
}
