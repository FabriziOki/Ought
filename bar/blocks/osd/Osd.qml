pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../../../"

// What the OSD shows, and the watchers that trigger it
Singleton {
    id: root

    property bool showing: false
    property string icon: ""
    // 0–1 of the bar, < 0 hides it
    property real value: -1
    property string label: ""
    // > 0 draws that many segments instead of a bar
    property int steps: 0
    property bool dim: false

    function show(icon: string, value: real, label: string, steps: int, dim: bool): void {
        if (!ready) return
        root.icon = icon
        root.value = value
        root.label = label
        root.steps = steps
        root.dim = dim
        showing = true
        hideTimer.restart()
    }

    Timer { id: hideTimer; interval: 1500; onTriggered: root.showing = false }

    // Startup, reloads and device switches are not changes
    readonly property bool ready: !settle.running
    Timer { id: settle; interval: 1500; running: true }

    // Volume
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    onSinkChanged: settle.restart()
    onSourceChanged: settle.restart()
    PwObjectTracker { objects: [root.sink, root.source] }

    function showVolume(): void {
        const a = sink?.audio
        if (!a) return
        const v = a.volume
        const pct = Math.round(v * 100)
        const level = v >= 0.66 ? "high" : v >= 0.33 ? "medium" : "low"
        show(a.muted ? Theme.get.icon("actions/24", "audio-volume-muted-blocking")
                     : Theme.get.icon("panel/24", `audio-volume-${level}`),
             Math.min(v, 1), a.muted ? "Muted" : `${pct}%`, 0, a.muted)
    }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumesChanged() { root.showVolume() }
        function onMutedChanged() { root.showVolume() }
    }

    // Mic
    Connections {
        target: root.source?.audio ?? null
        function onMutedChanged() {
            const m = root.source.audio.muted
            root.show(Theme.get.icon("panel/24", m ? "audio-input-microphone-muted" : "microphone-sensitivity-high"),
                      -1, m ? "Microphone off" : "Microphone on", 0, m)
        }
    }

    // Caps lock: the bind calls this, the LED says on/off
    function capsLock(): void { capsDelay.restart() }
    Timer { id: capsDelay; interval: 120; onTriggered: caps.running = true }
    Process {
        id: caps
        command: ["sh", "-c", "cat /sys/class/leds/*::capslock/brightness"]
        stdout: StdioCollector {
            onStreamFinished: {
                const on = text.split("\n").some(l => l.trim() !== "" && l.trim() !== "0")
                root.show(Theme.get.icon("panel/24", on ? "caps-lock-on" : "caps-lock-off"),
                          -1, on ? "Caps lock on" : "Caps lock off", 0, !on)
            }
        }
    }

    // Keyboard light: the laptop changes it, UPower reports it
    Process {
        running: true
        command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.UPower",
                  "--object-path", "/org/freedesktop/UPower/KbdBacklight"]
        stdout: SplitParser {
            onRead: line => {
                const m = line.match(/BrightnessChanged\w*\s*\((\d+)/)
                if (!m) return
                const n = parseInt(m[1])
                root.show(Theme.get.icon("panel/24", n > 0 ? "gpm-brightness-kbd" : "gpm-brightness-kbd-disabled"),
                          n / 3, n > 0 ? ["Off", "Low", "Medium", "High"][n] ?? `${n}` : "Off", 3, n === 0)
            }
        }
    }
}
