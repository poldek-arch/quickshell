import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core

// Drop-down island. A transparent overlay window sized for the largest state;
// only the animated card inside it receives input (see `mask`).
PanelWindow {
    id: win

    property bool open: false
    property string align: "center"      // "left" | "center" | "right"
    property real anchorX: 0             // left edge (left) or centre (center), in screen px
    property real islandWidth: 320
    property real islandHeight: 200      // animated
    property real maxHeight: islandHeight
    default property alias content: body.data

    readonly property int pad: Theme.shadowPad
    readonly property real cardX: {
        const w = islandWidth
        const m = Theme.edgeMargin
        const sw = screen ? screen.width : 1920
        let x = align === "right" ? sw - w - m
              : align === "center" ? anchorX - w / 2
              : anchorX
        return Math.max(m, Math.min(sw - w - m, x))
    }

    visible: open || card.progress > 0.001
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "islands"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors { top: true; left: true }
    margins {
        top: Theme.barHeight + Theme.islandGap - pad
        left: cardX - pad
    }

    implicitWidth: islandWidth + pad * 2
    implicitHeight: maxHeight + pad * 2
    mask: Region { item: card }

    Rectangle {
        id: card

        // 0 = hidden, 1 = open. Opens slower than it closes.
        property real progress: win.open ? 1 : 0
        Behavior on progress {
            NumberAnimation {
                duration: win.open ? Theme.durSlow : Theme.durBase
                easing.type: win.open ? Easing.OutCubic : Easing.InCubic
            }
        }

        x: win.pad
        y: win.pad - (1 - progress) * 10
        width: win.islandWidth
        height: win.islandHeight
        radius: Theme.islandRadius
        color: Theme.bg
        border.width: Theme.borderWidth
        border.color: Theme.border

        opacity: Math.min(1, progress * 1.6)
        scale: 0.97 + 0.03 * progress
        transformOrigin: Item.Top

        Behavior on height {
            NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
        }

        // soft shadow: three stacked, low-alpha rounds (no blur effect needed)
        Repeater {
            model: 3
            Rectangle {
                required property int index
                z: -1
                anchors.fill: parent
                anchors.margins: -(index + 1) * 3
                anchors.topMargin: -(index + 1) * 3 + 3
                anchors.bottomMargin: -(index + 1) * 3 - 3
                radius: Theme.islandRadius + (index + 1) * 3
                color: Qt.rgba(0, 0, 0, 0.10)
            }
        }

        Item {
            id: body
            anchors.fill: parent
            clip: true
        }
    }
}
