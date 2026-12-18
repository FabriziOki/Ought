import QtQuick
import "../../"

// Dot, or a thin line with line: true
Rectangle {
    property bool line: true

    implicitWidth: line ? 1 : Theme.get.scaled(4)
    implicitHeight: line ? Theme.get.scaled(14) : Theme.get.scaled(4)
    radius: width / 2
    color: Theme.get.textMuted
    opacity: line ? 0.5 : 0.8
}
