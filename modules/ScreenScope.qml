import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.core

// Everything that exists once per monitor: the bar, its islands and the
// click-outside-to-close layer.
Scope {
    id: scope

    required property var modelData
    property var allTags: []

    readonly property string name: modelData.name

    Bar {
        id: bar
        screen: scope.modelData
        monitorTags: {
            const monitor = scope.allTags.find(entry => entry.monitor === scope.name)
            return monitor ? monitor.tags : []
        }
    }

    // Transparent layer under the islands, below the bar. A click on it closes
    // whichever island is open on this monitor.
    PanelWindow {
        screen: scope.modelData
        visible: Ui.island !== "" && Ui.screen === scope.name
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; left: true; right: true; bottom: true }
        margins.top: Theme.barHeight

        MouseArea {
            anchors.fill: parent
            onClicked: Ui.close()
        }
    }

    MediaIsland {
        screen: scope.modelData
        originX: bar.mediaX
        originWidth: bar.mediaWidth
        open: Ui.isOpen("media", scope.name)
    }

    CalendarIsland {
        screen: scope.modelData
        originX: bar.clockX
        originWidth: bar.clockWidth
        open: Ui.isOpen("calendar", scope.name)
    }

    NotificationIsland {
        screen: scope.modelData
        originX: bar.bellX
        originWidth: bar.bellWidth
        open: Ui.isOpen("notifications", scope.name)
    }

    // Toasts appear on one monitor only (Config.toastMonitor, default: the first).
    Toast {
        screen: scope.modelData
        screenName: scope.name
        originX: bar.bellX
        originWidth: bar.bellWidth
        open: Ui.toastOpen && Ui.island !== "notifications" && Ui.toastScreen === scope.name
    }
}
