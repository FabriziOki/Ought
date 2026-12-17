import QtQuick
import QtQuick.Window
import "../../"

ShaderEffect {
    id: root

    property bool running: true
    property int fps: 60
    property int spinDuration: 2200
    property int stretchDuration: 1400

    property color fillColor: Theme.get.accent
    property color trackColor: Theme.get.progressBarBg
    property real thickness: 2.5

    // ms
    property real time: 0

    function ease(x: real): real {
        const t = Math.max(0, Math.min(1, x))
        return t * t * (3 - 2 * t)
    }

    // Used by the shader
    readonly property real size: width
    readonly property real pixel: 1 / Screen.devicePixelRatio
    readonly property real cycle: time / stretchDuration
    readonly property real head: ease(cycle % 1 * 2)
    readonly property real tail: ease(cycle % 1 * 2 - 1)
    readonly property real sweep: 0.6 + 4 * (head - tail)
    readonly property real start: (time / spinDuration * 2 * Math.PI + 4 * (Math.floor(cycle) + tail)) % (2 * Math.PI)

    implicitWidth: 20
    implicitHeight: 20
    fragmentShader: Qt.resolvedUrl("shaders/spinner.frag.qsb")

    Timer {
        property real last: 0
        interval: 1000 / root.fps
        running: root.running && root.visible
        repeat: true
        onRunningChanged: last = Date.now()
        onTriggered: {
            const now = Date.now()
            // Skip ahead at most 100ms
            root.time += Math.min(100, now - last)
            last = now
        }
    }
}
