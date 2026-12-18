import QtQuick
import QtQuick.Layouts
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    implicitWidth: 300
    implicitHeight: layout.implicitHeight + Theme.get.popupPadding * 2

    RowLayout {
        id: layout
        anchors.fill: parent
        anchors.margins: Theme.get.popupPadding
        anchors.leftMargin: Theme.get.popupPadding + 4
        anchors.rightMargin: Theme.get.popupPadding + 4
        spacing: 12

        Image {
            Layout.preferredWidth: 24
            Layout.preferredHeight: 24
            sourceSize: Qt.size(48, 48)
            fillMode: Image.PreserveAspectFit
            source: Osd.icon
            opacity: Osd.dim ? 0.5 : 1
        }

        // Bar
        Rectangle {
            visible: Osd.value >= 0 && Osd.steps === 0
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Theme.get.progressBarBg

            Rectangle {
                width: Math.max(parent.height, Osd.value * parent.width)
                height: parent.height
                radius: parent.radius
                color: Osd.dim ? Theme.get.textMuted : Theme.get.accent
                Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            }
        }

        // Segments
        Row {
            visible: Osd.steps > 0
            Layout.fillWidth: true
            spacing: 4

            Repeater {
                model: Osd.steps
                Rectangle {
                    required property int index
                    width: (parent.width - parent.spacing * (Osd.steps - 1)) / Osd.steps
                    height: 6
                    radius: 3
                    color: index < Math.round(Osd.value * Osd.steps) ? Theme.get.accent : Theme.get.progressBarBg
                    Behavior on color { ColorAnimation { duration: 120 } }
                }
            }
        }

        Text {
            Layout.fillWidth: Osd.value < 0
            Layout.minimumWidth: Osd.value >= 0 ? 44 : 0
            horizontalAlignment: Osd.value >= 0 ? Text.AlignRight : Text.AlignLeft
            text: Osd.label
            color: Osd.dim ? Theme.get.textMuted : Theme.get.textColor
            font.family: Theme.get.fontFamily
            font.pixelSize: Theme.get.bodySize
        }
    }
}
