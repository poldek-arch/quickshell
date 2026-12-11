import QtQuick
import qs.core

Item {
    id: root

    property string glyph
    property int size: Theme.iconSize
    property color color: Theme.text

    signal clicked()

    implicitWidth: 28
    implicitHeight: 28

    Rectangle {
        anchors.fill: parent
        radius: Theme.capsuleRadius - 1
        color: Theme.raised
        opacity: ma.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
    }

    Text {
        anchors.centerIn: parent
        text: root.glyph
        color: root.color
        font.family: Theme.mono
        font.pixelSize: root.size
        opacity: ma.containsMouse ? 1 : 0.72
        scale: ma.pressed ? 0.88 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.durFast } }
        Behavior on scale { NumberAnimation { duration: Theme.durFast; easing.type: Easing.OutCubic } }
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }
}
