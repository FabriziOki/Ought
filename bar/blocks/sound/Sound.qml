pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../components"
import "../../../"

BarBlock {
  id: root
  visible: Pipewire.ready

  property PwNode sink: Pipewire.defaultAudioSink

  onRightClicked: if (sink?.audio) sink.audio.muted = !sink.audio.muted
  // 5% per wheel step
  onScrolled: steps => {
    if (!sink?.audio) return
    sink.audio.muted = false
    sink.audio.volume = Math.max(0, Math.min(1.5, sink.audio.volume + steps * 0.05))
  }
  // null at startup
  property int volume: Math.round((sink?.audio?.volume ?? 0) * 100)
  property bool muted: sink?.audio?.muted ?? false
  property string level: {
    if (muted || volume === 0) return "off"
    if (volume >= 66) return "high"
    if (volume >= 33) return "medium"
    return "low"
  }

  content: RowLayout {
    spacing: -4 
    anchors.verticalCenter: parent.verticalCenter

    Item {
        Layout.preferredWidth: Theme.get.scaled(26)
        Layout.preferredHeight: Theme.get.scaled(26)
        Layout.alignment: Qt.AlignCenter

        Repeater {
            model: ["high", "medium", "low", "off"]
            Image {
                required property string modelData
                anchors.fill: parent
                source: Theme.get.icon("panel/24", `audio-volume-${modelData}`)
                opacity: root.level === modelData ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } }
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
        }
    }
  }

  PwObjectTracker { objects: [ sink ] }
}
