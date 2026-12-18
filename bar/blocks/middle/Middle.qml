import QtQuick
import "../../components"
import "../../../"

BarBlock {
  id: root
  content: Row {
    anchors.verticalCenter: parent.verticalCenter
    spacing: 12

    BarText {
      symbolText: ` ${Datetime.date}`
      anchors.verticalCenter: parent.verticalCenter
    }
    Separator {
      anchors.verticalCenter: parent.verticalCenter
    }
    BarText {
      symbolText: ` ${Datetime.time}`
      anchors.verticalCenter: parent.verticalCenter
    }
    Separator {
      anchors.verticalCenter: parent.verticalCenter
    }
    Image {
      source: Theme.get.icon("panel/24", Weather.descFromCode(Weather.weatherCode))
      width: Theme.get.scaled(26)
      height: Theme.get.scaled(26)
      anchors.verticalCenter: parent.verticalCenter
    }
    BarText {
      symbolText: Weather.loaded ? `${Math.round(Weather.tempC)}°C` : "--°C"
      anchors.verticalCenter: parent.verticalCenter
      // Old reading
      opacity: Weather.stale ? 0.5 : 1
    }
  }
}

