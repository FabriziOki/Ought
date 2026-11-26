import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../../"

Item {
  id: root
  required property Item wrapper  
  property string iconPath: "/home/oki/.local/share/icons/Gruvbox-Plus-Dark/panel/24/"
  property PwNode sink: Pipewire.defaultAudioSink
  property int volume: Math.round((sink?.audio?.volume ?? 0) * 100)
  property bool muted: sink?.audio?.muted ?? false
  property string level: {
    if (muted || volume === 0) return "off"
    if (volume >= 66) return "high"
    if (volume >= 33) return "medium"
    return "low"
  }
  
  implicitWidth: 300
  implicitHeight: 65
    
    ColumnLayout {
      anchors.fill: parent
      anchors.margins: 15
      spacing: 10
      
       RowLayout {
        Layout.fillWidth: true
        spacing: 8
        
        Item {
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32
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

        Text {
          text: `${Math.round(volumeSlider.value)}%`
          color: "#ebdbb2"
          font.family: "JetBrainsMono Nerd Font"
          font.pixelSize: 22
        }

      Slider {
        id: volumeSlider
        Layout.fillWidth: true
        from: 0
        to: 100
        value: root.volume
        // onMoved only fires on user drags, so external volume changes don't loop back
        onMoved: if (root.sink?.audio) root.sink.audio.volume = value / 100
        
          background: Rectangle {
                  x: volumeSlider.leftPadding
                  y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                  implicitWidth: 200
                  implicitHeight: 6
                  width: volumeSlider.availableWidth
                  height: volumeSlider.hovered ? 6 : 4
                  radius: volumeSlider.hovered ? 4 : 2
                  color: Theme.get.progressBarBg

                  Behavior on height {
                    NumberAnimation {
                      duration: 300
                      easing.type: Easing.OutCubic
                    }
                  }
                  
                  Behavior on radius {
                    NumberAnimation {
                      duration: 300
                      easing.type: Easing.OutCubic
                    }
                  }

                  Rectangle {
                    width: volumeSlider.visualPosition * parent.width
                    height: parent.height
                    color: volumeSlider.pressed ? "#bdae93" : "#928374"
                    radius: 3
                  }
                }
                
          handle: Rectangle {
            id: circle
            x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
            y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
            implicitWidth:  volumeSlider.hovered ? 16 : 12
            implicitHeight: volumeSlider.hovered ? 16 : 12
            radius: volumeSlider.hovered ? 14 : 10
            color: volumeSlider.pressed ? "#bdae93" : "#928374"
            border.color: "#ebdbb2"
            border.width: 2

            Behavior on height {
              NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
              }
            }
            
            Behavior on radius {
              NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
              }
            }
          }          
        }
      }      
  }
     PwObjectTracker { 
    objects: [ root.sink ] 
    }
  }
