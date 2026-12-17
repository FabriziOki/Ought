import QtQuick
import "../../"

// Bar, popup and corners in one shape
ShaderEffect {
    id: root

    required property Item popup
    property real barHeight: 35
    property real radius: Theme.get.barCornerRadius
    property real power: Theme.get.barCornerPower
    property color fillColor: Theme.get.popupBgColor

    // Used by the shader
    readonly property real w: width
    readonly property real h: height
    readonly property real popupLeft: popup.x
    readonly property real popupRight: popup.x + popup.width
    readonly property real popupHeight: popup.visible ? popup.height : 0

    height: Math.ceil(barHeight + popupHeight + radius + 1)
    fragmentShader: Qt.resolvedUrl("shaders/barshape.frag.qsb")
}
