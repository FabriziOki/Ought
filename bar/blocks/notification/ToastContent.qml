import QtQuick
import QtQuick.Layouts
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    readonly property var toast: NotificationManager.current
    readonly property color typeColor: {
        switch (toast?.type) {
        case "success": return "#b8bb26"
        case "error": return Theme.get.error
        case "warning": return "#fabd2f"
        default: return Theme.get.accent
        }
    }

    implicitWidth: 320
    implicitHeight: Math.max(64, layout.implicitHeight + 20)

    MouseArea {
        anchors.fill: parent
        cursorShape: root.toast?.notification ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            if (root.toast?.notification) NotificationManager.activate(root.toast.notification)
            NotificationManager._next()
        }
    }

    // Type stripe
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: Theme.get.popupPadding
        anchors.verticalCenter: parent.verticalCenter
        width: 3
        height: parent.height - 24
        radius: 2
        color: root.typeColor
    }

    RowLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Theme.get.popupPadding + 13
        anchors.rightMargin: Theme.get.popupPadding + 4
        spacing: 12

        Image {
            visible: status === Image.Ready
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32
            sourceSize: Qt.size(64, 64)
            fillMode: Image.PreserveAspectFit
            source: root.toast?.iconUrl ?? ""
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.toast?.title ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.get.textColor
                font.family: Theme.get.fontFamily
                font.pixelSize: Theme.get.bodySize
                font.weight: 700
            }
            Caption {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.toast?.message ?? ""
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
    }
}
