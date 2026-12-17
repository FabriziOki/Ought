import QtQuick
import "../../"

Rectangle {
    id: toggleRoot 
    
    property bool checked: false
    signal toggled(bool newState)
    property color checkedColor: Theme.get.accent
    property color uncheckedColor: "#665c54"
    property color checkedColorButton: "#ebdbb2"
    property color uncheckedColorButton: "#a89984"
    property alias pressed: switchMouseArea.pressed
    property alias hovered: switchMouseArea.containsMouse
    
    implicitWidth: 44
    implicitHeight: 24
    radius: height / 2
    color: checked ? checkedColor : uncheckedColor

    Behavior on color { ColorAnimation { duration: 200 } }

    // Handle
    Rectangle {
        id: handle
        width: parent.height - 6
        height: width
        radius: width / 2
        color: toggleRoot.checked ? toggleRoot.checkedColorButton : toggleRoot.uncheckedColorButton
        anchors.verticalCenter: parent.verticalCenter
        
        x: toggleRoot.checked ? (parent.width - width - 3) : 3
        
        Behavior on x { 
            NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } 
        }
    }

    MouseArea {
        id: switchMouseArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        
        onClicked: toggleRoot.toggled(!toggleRoot.checked)
    }
}
