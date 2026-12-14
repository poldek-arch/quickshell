import QtQuick
import qs.core
import qs.services
import qs.components

// Fixed width on purpose: the capsule never changes size, so the clock
// stays exactly centred.
Capsule {
    width: 76

    Row {
        anchors.centerIn: parent
        spacing: 0

        Repeater {
            model: Time.hhmm.length

            delegate: Item {
                id: digit
                required property int index

                width: 12
                height: 22
                clip: true

                property string incoming: Time.hhmm.charAt(index)
                property bool ready: false

                Text {
                    id: current
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 0
                    text: Time.hhmm.charAt(digit.index)
                    color: Theme.text
                    font.family: Theme.mono
                    font.pixelSize: 16
                    font.weight: Font.Medium
                }

                Text {
                    id: next
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: digit.height
                    text: ""
                    color: Theme.text
                    font.family: Theme.mono
                    font.pixelSize: 16
                    font.weight: Font.Medium
                }

                Component.onCompleted: ready = true

                onIncomingChanged: {
                    if (!ready || incoming === current.text)
                        return

                    next.text = incoming
                    next.y = height
                    current.y = 0
                    roll.restart()
                }

                ParallelAnimation {
                    id: roll

                    NumberAnimation {
                        target: current
                        property: "y"
                        to: -digit.height
                        duration: 260
                        easing.type: Easing.OutCubic
                    }

                    NumberAnimation {
                        target: next
                        property: "y"
                        to: 0
                        duration: 260
                        easing.type: Easing.OutCubic
                    }

                    onFinished: {
                        current.text = next.text
                        current.y = 0
                        next.y = digit.height
                    }
                }
            }
        }
    }
}
