import QtQuick
import QtQuick.Layouts
import "../../"

RowLayout {
    id: root

    property string title
    property string icon
    property bool busy: false
    property bool checked: false
    property bool toggleEnabled: true
    signal toggled(bool newState)

    Layout.fillWidth: true
    Layout.leftMargin: 4
    spacing: 10

    Image {
        visible: root.icon !== ""
        source: root.icon
        sourceSize: Qt.size(22, 22)
        opacity: root.checked ? 1 : 0.6
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    Text {
        Layout.fillWidth: true
        text: root.title
        color: Theme.get.textColor
        font.family: Theme.get.fontFamily
        font.pixelSize: Theme.get.titleSize
        font.weight: 700
    }
    LoadingCircle {
        visible: root.busy
        running: visible
    }
    ToggleSwitch {
        enabled: root.toggleEnabled
        opacity: enabled ? 1 : 0.4
        checked: root.checked
        onToggled: newState => root.toggled(newState)
    }
}
