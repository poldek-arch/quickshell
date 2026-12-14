import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core

// Island that grows out of its trigger capsule. One `progress` value (0..1)
// drives position, size and corner radius, so the capsule visibly morphs into
// the island and back. Content is laid out once at its final size and revealed
// by the growing card (see Reveal for the staggered fade).
//
// The overlay window is transparent and sized for the largest state; only the
// card receives input (see `mask`).
PanelWindow {
    id: win

    property bool open: false
    property string align: "center"      // "left" | "center" | "right" (relative to the capsule)
    property real originX: 0             // trigger capsule, screen px
    property real originWidth: 80
    property real islandWidth: 320
    property real islandHeight: 200      // may change while open (animated)
    property real maxHeight: islandHeight
    default property alias content: body.data

    readonly property real progress: card.progress

    // capsule geometry is frozen while open, so the island never jitters
    // when the bar relayouts underneath it
    property real fromX: originX
    property real fromW: originWidth
    onOpenChanged: if (open) { fromX = originX; fromW = originWidth }

    readonly property int shadowPad: Theme.shadowPad
    readonly property real capTop: (Theme.barHeight - Theme.capsuleHeight) / 2
    readonly property real finalY: Theme.barHeight + Theme.islandGap

    readonly property real cardX: {
        const w = islandWidth
        const m = Theme.edgeMargin
        const sw = screen ? screen.width : 1920
        const x = align === "right" ? fromX + fromW - w
                : align === "center" ? fromX + fromW / 2 - w / 2
                : fromX
        return Math.max(m, Math.min(sw - w - m, x))
    }
    readonly property real winLeft: Math.min(cardX, fromX) - shadowPad
    readonly property real winRight: Math.max(cardX + islandWidth, fromX + fromW) + shadowPad

    visible: open || card.progress > 0.001
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "islands"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors { top: true; left: true }
    margins {
        top: 0
        left: winLeft
    }

    implicitWidth: winRight - winLeft
    implicitHeight: finalY + maxHeight + shadowPad
    mask: Region { item: card }

    Rectangle {
        id: card

        // 0 = capsule, 1 = open. Opens with a long settle, closes quicker.
        property real progress: win.open ? 1 : 0
        Behavior on progress {
            NumberAnimation {
                duration: win.open ? Theme.durOpen : Theme.durClose
                easing.type: Easing.BezierSpline
                easing.bezierCurve: win.open ? Theme.easeOut : Theme.easeIn
            }
        }

        // smoothed target height, so content changes (new notification) grow the island
        property real height_: win.islandHeight
        Behavior on height_ {
            NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
        }

        readonly property real p: progress

        x: win.fromX - win.winLeft + (win.cardX - win.fromX) * p
        y: win.capTop + (win.finalY - win.capTop) * p
        width: win.fromW + (win.islandWidth - win.fromW) * p
        height: Theme.capsuleHeight + (height_ - Theme.capsuleHeight) * p
        radius: Theme.capsuleRadius + (Theme.islandRadius - Theme.capsuleRadius) * p

        color: Theme.bg
        border.width: Theme.borderWidth
        border.color: Qt.rgba(1, 1, 1, 0.08 + 0.04 * p)

        // the first few percent are a hand-over from the real capsule
        opacity: Math.min(1, p * 8)

        // soft shadow: stacked low-alpha rounds, no blur effect needed
        Repeater {
            model: 3
            Rectangle {
                required property int index
                z: -1
                opacity: card.p
                anchors.fill: parent
                anchors.margins: -(index + 1) * 3
                anchors.topMargin: -(index + 1) * 3 + 3
                anchors.bottomMargin: -(index + 1) * 3 - 3
                radius: card.radius + (index + 1) * 3
                color: Qt.rgba(0, 0, 0, 0.10)
            }
        }

        Item {
            anchors.fill: parent
            clip: true

            // fixed final size, aligned like the island is to its capsule
            Item {
                id: body
                width: win.islandWidth
                height: win.islandHeight
                x: win.align === "right" ? parent.width - width
                 : win.align === "center" ? (parent.width - width) / 2 : 0
            }
        }
    }
}
