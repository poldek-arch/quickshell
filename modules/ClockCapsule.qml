import QtQuick
import qs.core
import qs.services
import qs.components

// Fixed width on purpose: the capsule never changes size, so the clock
// stays exactly centred.
Capsule {
    id: root

    width: 76

    property string timeValue: Time.hhmm
    property bool initialized: false

    Item {
        id: clockFace
        anchors.fill: parent
        clip: true

        Text {
            id: previousTime
            width: parent.width
            height: parent.height
            x: 0
            y: 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.mono
            font.pixelSize: 16
            font.weight: Font.Medium
            color: Theme.text
            opacity: 0
        }

        Text {
            id: currentTime
            width: parent.width
            height: parent.height
            x: 0
            y: 0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.mono
            font.pixelSize: 16
            font.weight: Font.Medium
            color: Theme.text
        }
    }

    Component.onCompleted: {
        currentTime.text = timeValue
        initialized = true
    }

    onTimeValueChanged: {
        if (!initialized || timeValue === currentTime.text)
            return

        roll.stop()
        previousTime.text = currentTime.text
        previousTime.y = 0
        previousTime.opacity = 1

        currentTime.text = timeValue
        currentTime.y = clockFace.height
        roll.start()
    }

    ParallelAnimation {
        id: roll

        NumberAnimation {
            target: previousTime
            property: "y"
            to: -clockFace.height
            duration: 260
            easing.type: Easing.InOutCubic
        }

        NumberAnimation {
            target: currentTime
            property: "y"
            to: 0
            duration: 260
            easing.type: Easing.InOutCubic
        }

        onFinished: {
            previousTime.opacity = 0
            previousTime.y = 0
        }
    }
}
