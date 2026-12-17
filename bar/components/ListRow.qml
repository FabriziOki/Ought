import QtQuick
import QtQuick.Layouts
import "../../"

Rectangle {
    id: root

    property string icon
    property string fallbackIcon
    property string title
    property string subtitle
    property string error
    property bool active: false
    property bool busy: false
    property bool locked: false
    property bool hasOptions: false
    property bool expanded: false
    default property alias content: extra.data

    signal clicked()
    signal optionsClicked()

    implicitHeight: layout.implicitHeight
    radius: Theme.get.cardRadius
    color: mouse.containsMouse || expanded
        ? Qt.lighter(Theme.get.popupItemBgOnColor, 1.4) : Theme.get.popupItemBgOnColor
    Behavior on color { ColorAnimation { duration: 150 } }

    ColumnLayout {
        id: layout
        width: parent.width
        spacing: 0

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 46

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.clicked()
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 10

                Image {
                    id: image
                    property bool failed: false
                    source: failed ? root.fallbackIcon : root.icon
                    sourceSize: Qt.size(22, 22)
                    opacity: root.active ? 1 : 0.6
                    onStatusChanged: if (status === Image.Error && root.fallbackIcon) failed = true
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        text: root.title
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: Theme.get.textColor
                        font.family: Theme.get.fontFamily
                        font.pixelSize: Theme.get.bodySize
                        font.weight: root.active ? 700 : 400
                    }
                    Caption {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: root.error || root.subtitle
                        color: root.error ? Theme.get.error : Theme.get.textMuted
                    }
                }

                LoadingCircle {
                    Layout.rightMargin: 4
                    visible: root.busy
                    running: visible
                }
                Rectangle {
                    Layout.rightMargin: root.hasOptions ? 0 : 8
                    implicitWidth: 8
                    implicitHeight: 8
                    radius: 4
                    color: Theme.get.accent
                    visible: root.active
                }
                Image {
                    Layout.rightMargin: 8
                    visible: root.locked && !root.busy
                    source: Theme.get.icon("actions/24", "object-locked")
                    sourceSize: Qt.size(16, 16)
                    opacity: 0.6
                }
                IconButton {
                    implicitWidth: 28
                    implicitHeight: 28
                    iconSize: 16
                    visible: root.hasOptions
                    source: Theme.get.icon("actions/24", root.expanded ? "go-up" : "go-down")
                    onClicked: root.optionsClicked()
                }
            }
        }

        // Expanded content
        ColumnLayout {
            id: extra
            Layout.fillWidth: true
            Layout.margins: 12
            Layout.topMargin: 4
            visible: root.expanded
        }
    }
}
