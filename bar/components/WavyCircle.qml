import QtQuick
import QtQuick.Window

ShaderEffect {
    id: root

    property color fillColor: "#fe8019"
    property real waves: 8
    property real baseRadius: 35

    // Seconds, set by the parent
    property real time: 0

    // Rotation
    property int spinDuration: 2000
    property bool spinClockwise: true
    // Breathing
    property real minAmplitude: 2
    property real maxAmplitude: 8
    property int breathDuration: 1500

    // Used by the shader
    readonly property real size: width
    readonly property real pixel: 1 / Screen.devicePixelRatio
    readonly property real angle: (time * 1000 / spinDuration % 1) * 2 * Math.PI * (spinClockwise ? 1 : -1)
    readonly property real waveAmplitude: {
        const breath = (1 - Math.cos(time * 1000 / breathDuration * Math.PI)) / 2
        return minAmplitude + (maxAmplitude - minAmplitude) * breath
    }

    width: 100
    height: width
    fragmentShader: Qt.resolvedUrl("shaders/wavy.frag.qsb")
}
