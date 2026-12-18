pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../../../"

// Screen brightness through logind
Singleton {
    id: root

    readonly property string device: "amdgpu_bl1"
    readonly property real step: 0.05
    property int max: 0
    property int current: 0

    FileView { id: maxFile; path: `/sys/class/backlight/${root.device}/max_brightness` }
    FileView { id: curFile; path: `/sys/class/backlight/${root.device}/brightness` }

    // One step, Hyprland repeats while held
    function change(dir: int): void {
        // Re-read, something else may have changed it
        maxFile.reload(); curFile.reload()
        maxFile.waitForJob(); curFile.waitForJob()
        max = parseInt(maxFile.text())
        current = parseInt(curFile.text())
        if (!(max > 0) || isNaN(current)) return

        const pct = Math.round((current / max + dir * step) / step) * step
        const target = Math.round(Math.min(1, Math.max(0.01, pct)) * max)
        if (target === current) return
        current = target
        setter.command = ["busctl", "call", "org.freedesktop.login1", "/org/freedesktop/login1/session/auto",
                          "org.freedesktop.login1.Session", "SetBrightness", "ssu", "backlight", device, `${target}`]
        setter.running = true

        const p = target / max
        Osd.show(Theme.get.icon("panel/24", p >= 0.5 ? "brightness-high" : "brightness-low"),
                 p, `${Math.round(p * 100)}%`, 0, false)
    }

    Process { id: setter }

}
