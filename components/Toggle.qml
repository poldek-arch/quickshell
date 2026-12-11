import QtQuick
import qs.core

Item {
    id: root

    property bool checked: false
    signal toggled()

    implicitWidth: 26
    implicitHeight: 14

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.raised
        border.width: Theme.borderWidth
        border.color: root.checked ? Theme.accent : Theme.border
        Behavior on color { ColorAnimation { duration: Theme.durBase } }
        Behavior on border.color { ColorAnimation { duration: Theme.durBase } }
    }

    Rectangle {
        width: 10
        height: 10
        radius: 5
        y: 2
        x: root.checked ? root.width - width - 2 : 2
        color: root.checked ? Theme.bg : Theme.textDim
        Behavior on x { NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.durBase } }
    }

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        onClicked: root.toggled()
    }
}
