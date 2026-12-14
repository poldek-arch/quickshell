pragma Singleton
import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import qs.core

// Notification daemon (replaces mako / dunst), Do-Not-Disturb and toast state.
Singleton {
    id: root

    property bool dnd: false
    property var toast: ({ app: "", summary: "", body: "", icon: "" })

    readonly property var list: server.trackedNotifications
    readonly property int count: list.values.length

    // notification id -> time received (ms)
    property var received: ({})

    function clear() {
        list.values.slice().forEach(n => n.dismiss())
    }

    function timeOf(n) {
        return received[n.id] || Date.now()
    }

    function ago(ms, now) {
        const s = Math.max(0, Math.floor((now - ms) / 1000))
        if (s < 60) return "now"
        const m = Math.floor(s / 60)
        if (m < 60) return m + "m"
        const h = Math.floor(m / 60)
        if (h < 24) return h + "h"
        return Math.floor(h / 24) + "d"
    }

    // Best available icon for a notification, or "" (caller draws a fallback).
    function iconFor(n) {
        if (n.image && n.image !== "") return n.image
        if (n.appIcon && n.appIcon !== "") {
            if (n.appIcon.startsWith("/")) return "file://" + n.appIcon
            const p = Quickshell.iconPath(n.appIcon, true)
            if (p) return p
        }
        return ""
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        imageSupported: true

        onNotification: n => {
            const r = root.received
            r[n.id] = Date.now()
            root.received = r
            n.tracked = true

            if (root.dnd || Ui.island === "notifications")
                return

            root.toast = {
                app: n.appName,
                summary: n.summary,
                body: n.body,
                icon: root.iconFor(n)
            }
            Ui.toastOpen = true
            toastTimer.restart()
        }
    }

    Timer {
        id: toastTimer
        interval: Config.toastSeconds * 1000
        onTriggered: Ui.toastOpen = false
    }
}
