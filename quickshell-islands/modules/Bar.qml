import Quickshell
import QtQuick
import qs.core

// The top bar: tags (unchanged) + player on the left, clock centred,
// notifications on the right. The window is transparent; only capsules draw.
PanelWindow {
    id: bar

    property var monitorTags: []

    // capsule geometry (screen px): each island grows out of its capsule
    readonly property real mediaX: media.x
    readonly property real mediaWidth: media.width
    readonly property real clockX: clock.x
    readonly property real clockWidth: clock.width
    readonly property real bellX: bellCapsule.x
    readonly property real bellWidth: bellCapsule.width

    exclusiveZone: 30
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: "transparent"

    Tags {
        id: tags
        anchors.left: parent.left
        anchors.leftMargin: Theme.edgeMargin
        anchors.verticalCenter: parent.verticalCenter
        tags: bar.monitorTags
    }

    MediaCapsule {
        id: media
        anchors.left: tags.right
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        active: Ui.isOpen("media", bar.screen.name)
        // never grow into the clock
        maxWidth: Math.min(Config.mediaMaxWidth, clock.x - x - 16)
        onClicked: Ui.toggle("media", bar.screen.name)
    }

    ClockCapsule {
        id: clock
        x: Math.round((bar.width - width) / 2)
        anchors.verticalCenter: parent.verticalCenter
        active: Ui.isOpen("calendar", bar.screen.name)
        onClicked: Ui.toggle("calendar", bar.screen.name)
    }

    BellCapsule {
        id: bellCapsule
        anchors.right: parent.right
        anchors.rightMargin: Theme.edgeMargin
        anchors.verticalCenter: parent.verticalCenter
        active: Ui.isOpen("notifications", bar.screen.name)
        onClicked: Ui.toggle("notifications", bar.screen.name)
    }
}
