import QtQuick
import qs.core

// Horizontal 0..1 slider. Thin at rest, thickens and shows a knob on hover.
Item {
    id: root

    property real value: 0
    property color fill: Theme.text
    property real wheelStep: 0.05

    signal moved(real value)

    readonly property bool engaged: ma.containsMouse || ma.pressed

    implicitWidth: 120
    implicitHeight: 20
    opacity: enabled ? 1 : 0.4

    function clamp(v) { return Math.max(0, Math.min(1, v)) }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: root.engaged ? 6 : 4
        radius: height / 2
        color: Theme.raised
        Behavior on height { NumberAnimation { duration: Theme.durFast } }

        Rectangle {
            id: bar
            width: parent.width * root.clamp(root.value)
            height: parent.height
            radius: parent.radius
            color: root.fill
            Behavior on width {
                enabled: !ma.pressed
                NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic }
            }
        }
    }

    Rectangle {
        width: 12
        height: 12
        radius: 6
        color: Theme.text
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(root.width - width, bar.width - width / 2))
        opacity: root.engaged ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        onPressed: mouse => root.moved(root.clamp(mouse.x / width))
        onPositionChanged: mouse => { if (pressed) root.moved(root.clamp(mouse.x / width)) }
        onWheel: wheel => root.moved(
            root.clamp(root.value + (wheel.angleDelta.y > 0 ? 1 : -1) * root.wheelStep))
    }
}
