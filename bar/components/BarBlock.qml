import QtQuick
import QtQuick.Layouts
import "../../"

Rectangle {
  id: root
  property int leftPadding: 5
  property int rightPadding: 5

  Layout.preferredWidth: contentContainer.implicitWidth + leftPadding + rightPadding
  Layout.preferredHeight: 30
  Layout.alignment: Qt.AlignVCenter
  radius: 5

  property Item content
  property Item mouseArea: mouseArea

  property string text
  property bool dim: false
  property bool underline: false
  property var onClicked: function() {}
  signal leftClicked()
  signal rightClicked()
  signal middleClicked()
  // Wheel steps, positive is up
  signal scrolled(int steps)
  property var onHoveredChanged: function() {}

  property color hoveredBgColor: Theme.get.barHoverColor

  // From the bar, a block's own containsMouse can stick after a click
  readonly property bool highlighted: BarHover.block === root
  color: highlighted ? hoveredBgColor : "transparent"

  Behavior on color {
    ColorAnimation {
      duration: 200
      easing.type: Easing.OutQuad
    }
  }

  Item {
    id: contentContainer
    implicitWidth:  content.implicitWidth
    implicitHeight: content.implicitHeight
    anchors.centerIn: parent
    children: content
  }

  MouseArea {
    id: mouseArea
    anchors.fill: root
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onClicked: mouse => {
      if (mouse.button === Qt.RightButton) return root.rightClicked()
      if (mouse.button === Qt.MiddleButton) return root.middleClicked()
      root.onClicked()
      root.leftClicked()
    }
    onWheel: wheel => {
      const steps = Math.round(wheel.angleDelta.y / 120)
      if (steps !== 0) root.scrolled(steps)
    }
    onContainsMouseChanged: root.onHoveredChanged()
    cursorShape: Qt.PointingHandCursor
  }

   Rectangle {
    id: wsLine
    width: parent.width
    height: 2
    radius: 50

    color: {
      if (parent.underline)
        return "#928374";
      return "transparent";
    }
    anchors.bottom: parent.bottom
  }
}

