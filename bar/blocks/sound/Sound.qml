pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../components"

BarBlock {
  id: root
  visible: Pipewire.ready

  property PwNode sink: Pipewire.defaultAudioSink
  property string iconPath: "/home/oki/.local/share/icons/Gruvbox-Plus-Dark/panel/24/"
  property string iconPath2: "/home/oki/.local/share/icons/Gruvbox-Plus-Dark/actions/24/"
  // sink is null until PipeWire finishes connecting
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
        Layout.preferredWidth: 26
        Layout.preferredHeight: 26
        Layout.alignment: Qt.AlignCenter

        Repeater {
            model: ["high", "medium", "low", "off"]
            Image {
                required property string modelData
                anchors.fill: parent
                source: `file://${root.iconPath}audio-volume-${modelData}.svg`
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
