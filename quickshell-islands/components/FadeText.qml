import QtQuick
import qs.core

// Text that cross-fades when its source changes (track titles, digits, labels).
Text {
    id: root

    property string source: ""

    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.fontBase
    elide: Text.ElideRight

    Component.onCompleted: text = source
    onSourceChanged: {
        if (source === text) return
        swap.restart()
    }

    SequentialAnimation {
        id: swap
        NumberAnimation { target: root; property: "opacity"; to: 0; duration: 90; easing.type: Easing.InQuad }
        ScriptAction { script: root.text = root.source }
        NumberAnimation { target: root; property: "opacity"; to: 1; duration: 160; easing.type: Easing.OutCubic }
    }
}
