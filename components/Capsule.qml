import QtQuick
import qs.core

// A bar capsule: same height and radius as the tags. Borderless at rest,
// a hairline appears on hover / while its island is open.
Rectangle {
    id: root

    property bool active: false
    readonly property bool hovered: ma.containsMouse
    default property alias content: inner.data

    signal clicked()
    signal scrolled(var wheel)

    implicitHeight: Theme.capsuleHeight
    radius: Theme.capsuleRadius
    color: active || hovered ? Theme.hover : Theme.bg
    border.width: Theme.borderWidth
    border.color: active ? Theme.borderStrong : hovered ? Theme.border : "transparent"

    scale: ma.pressed ? 0.97 : 1

    Behavior on color { ColorAnimation { duration: Theme.durFast } }
    Behavior on border.color { ColorAnimation { duration: Theme.durFast } }
    Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }

    Item {
        id: inner
        anchors.fill: parent
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
        onWheel: wheel => root.scrolled(wheel)
    }
}
