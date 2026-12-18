pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Toasts, plus the desktop notification server for apps
Singleton {
    id: root

    // Toast shown now: iconUrl, title, message, type, duration, notification
    property var current: null
    property bool active: false

    // Only critical notifications pop up
    property bool doNotDisturb: false
    // Unread since the popout was last opened
    property int unread: 0

    readonly property var history: [...server.trackedNotifications.values].reverse()
    // Arrival time by notification id
    property var times: ({})

    property var _queue: []
    readonly property int maxQueue: 5

    // Internal toasts, icon relative to the icon theme
    function send(toast): void {
        if (toast.icon) toast.iconUrl = Theme.get.iconRoot + "/" + toast.icon
        _push(toast)
    }

    function clearAll(): void {
        for (const n of [...server.trackedNotifications.values]) n.dismiss()
    }

    // Default action if there is one, then dismiss
    function activate(n): void {
        const action = n?.actions.find(a => a.identifier === "default")
        if (action) action.invoke()
        n?.dismiss()
    }

    function iconFor(n): string {
        if (n.image) return n.image
        const icon = n.appIcon || n.desktopEntry
        if (!icon) return ""
        if (icon.startsWith("/")) return "file://" + icon
        if (icon.includes("://")) return icon
        return Quickshell.iconPath(icon, true)
    }

    function _push(toast): void {
        if (!active) _show(toast)
        else if (_queue.length < maxQueue) _queue.push(toast)
    }

    function _show(toast): void {
        current = toast
        active = true
        dismissTimer.interval = toast.duration ?? 2500
        dismissTimer.restart()
    }

    function _next(): void {
        if (_queue.length > 0) {
            _show(_queue.shift())
        } else {
            // Keep current, the toast is still closing
            active = false
        }
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        imageSupported: true
        actionsSupported: true

        onNotification: n => {
            // Kept from before a reload, already shown
            if (n.lastGeneration) {
                n.tracked = true
                return
            }
            const critical = n.urgency === NotificationUrgency.Critical
            if (!n.transient) {
                n.tracked = true
                root.times[n.id] = new Date()
                root.unread++
            }
            if (root.doNotDisturb && !critical) return

            root._push({
                iconUrl: root.iconFor(n),
                title: n.summary || n.appName,
                message: n.body,
                type: critical ? "error" : "info",
                duration: critical ? 10000 : n.expireTimeout > 0 ? Math.min(n.expireTimeout, 10000) : 5000,
                notification: n
            })
        }
    }

    Timer {
        id: dismissTimer
        onTriggered: root._next()
    }
}
