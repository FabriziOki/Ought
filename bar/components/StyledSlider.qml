import QtQuick
import QtQuick.Controls
import "../../"

Slider {
    id: root

    property color fillColor: Theme.get.accent

    implicitHeight: 20
    padding: 0
    opacity: enabled ? 1 : 0.5

    HoverHandler { cursorShape: Qt.PointingHandCursor }

    background: Rectangle {
        y: (root.height - height) / 2
        width: root.width
        height: root.hovered || root.pressed ? 8 : 6
        radius: height / 2
        color: Theme.get.progressBarBg
        Behavior on height { NumberAnimation { duration: 150 } }

        Rectangle {
            width: Math.max(parent.height, root.visualPosition * parent.width)
            height: parent.height
            radius: parent.radius
            color: root.fillColor
            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    handle: Rectangle {
        x: root.visualPosition * (root.width - width)
        y: (root.height - height) / 2
        width: 14
        height: 14
        radius: 7
        color: Theme.get.textColor
        scale: root.hovered || root.pressed ? 1 : 0
        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    }
}
