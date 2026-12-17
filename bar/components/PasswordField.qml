import QtQuick
import "../../"

Rectangle {
    id: root

    property alias text: input.text
    property bool revealed: false
    signal accepted()
    signal cancelled()

    function focusInput() { input.forceActiveFocus() }

    implicitHeight: 34
    radius: height / 2
    color: Theme.get.popupBgColor
    border.width: 1
    border.color: input.activeFocus ? Theme.get.accent : Theme.get.progressBarBg

    TextInput {
        id: input
        anchors.left: parent.left
        anchors.right: eye.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        echoMode: root.revealed ? TextInput.Normal : TextInput.Password
        inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
        color: Theme.get.textColor
        selectionColor: Theme.get.accent
        font.family: Theme.get.fontFamily
        font.pixelSize: Theme.get.bodySize
        onAccepted: root.accepted()
        Keys.onEscapePressed: root.cancelled()

        Text {
            visible: !input.text
            text: "Password"
            color: Theme.get.textMuted
            opacity: 0.6
            font: input.font
        }
    }

    IconButton {
        id: eye
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: 26
        implicitHeight: 26
        iconSize: 16
        source: Theme.get.icon("actions/24", root.revealed ? "view-hidden" : "view-visible")
        onClicked: root.revealed = !root.revealed
    }
}
