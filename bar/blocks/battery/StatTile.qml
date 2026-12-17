import QtQuick
import QtQuick.Layouts
import "../../components"
import "../../../"

Rectangle {
    id: root

    property string value
    property string label
    property color valueColor: Theme.get.textColor

    Layout.fillWidth: true
    // Equal widths
    Layout.preferredWidth: 1
    implicitHeight: 52
    radius: Theme.get.cardRadius
    color: Theme.get.popupItemBgOnColor

    Column {
        anchors.centerIn: parent

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.value
            color: root.valueColor
            font.family: Theme.get.fontFamily
            font.pixelSize: Theme.get.bodySize
            font.weight: 700
        }
        Caption {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.label
        }
    }
}
