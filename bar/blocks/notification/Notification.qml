pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../components"
import "../../../"

BarBlock {
  id: root
  
  content: RowLayout {
    spacing: 0  
    Image {
      source: Theme.get.icon("apps/16", "preferences-desktop-notification-bell")
      fillMode: Image.PreserveAspectFit
      smooth: true
      sourceSize: Qt.size(Theme.get.scaled(20), Theme.get.scaled(20))
    }
  }
}
