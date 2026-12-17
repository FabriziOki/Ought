pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

    property PwNode sink: Pipewire.defaultAudioSink
    property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    property int volume: Math.round((sink?.audio?.volume ?? 0) * 100)
    property bool muted: sink?.audio?.muted ?? false
    property string level: {
        if (muted || volume === 0) return "muted"
        if (volume >= 66) return "high"
        if (volume >= 33) return "medium"
        return "low"
    }

    implicitWidth: 320
    implicitHeight: layout.implicitHeight + Theme.get.popupPadding * 2

    PwObjectTracker { objects: [root.sink] }

    ColumnLayout {
        id: layout
        anchors.fill: parent
        anchors.margins: Theme.get.popupPadding
        spacing: Theme.get.popupGap

        // Volume
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            IconButton {
                implicitWidth: 36
                implicitHeight: 36
                iconSize: 26
                source: root.level === "muted"
                    ? Theme.get.icon("actions/24", "audio-volume-muted-blocking")
                    : Theme.get.icon("panel/24", `audio-volume-${root.level}`)
                onClicked: if (root.sink?.audio) root.sink.audio.muted = !root.muted
            }

            StyledSlider {
                Layout.fillWidth: true
                to: 100
                stepSize: 1
                value: root.volume
                fillColor: root.muted ? Theme.get.textMuted : Theme.get.accent
                onMoved: if (root.sink?.audio) root.sink.audio.volume = value / 100
            }

            Text {
                Layout.preferredWidth: 42
                horizontalAlignment: Text.AlignRight
                text: `${root.volume}%`
                color: root.muted ? Theme.get.textMuted : Theme.get.textColor
                font.family: Theme.get.fontFamily
                font.pixelSize: Theme.get.titleSize
                font.weight: 700
            }
        }

        // Outputs
        Repeater {
            model: root.sinks

            Rectangle {
                id: output
                required property PwNode modelData
                readonly property bool active: modelData === root.sink
                readonly property string name: modelData.description || modelData.name

                Layout.fillWidth: true
                Layout.preferredHeight: 36
                radius: Theme.get.cardRadius
                color: mouse.containsMouse ? Theme.get.progressBarBg : Theme.get.popupItemBgOnColor
                Behavior on color { ColorAnimation { duration: 150 } }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Image {
                        source: Theme.get.icon("actions/24", /head|buds|bluez/i.test(output.name + output.modelData.name) ? "headphones" : "speaker")
                        sourceSize: Qt.size(18, 18)
                        opacity: output.active ? 1 : 0.5
                    }
                    Text {
                        Layout.fillWidth: true
                        text: output.name
                        color: output.active ? Theme.get.textColor : Theme.get.textMuted
                        elide: Text.ElideRight
                        font.family: Theme.get.fontFamily
                        font.pixelSize: Theme.get.captionSize
                    }
                    Rectangle {
                        implicitWidth: 8
                        implicitHeight: 8
                        radius: 4
                        color: Theme.get.accent
                        visible: output.active
                    }
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Pipewire.preferredDefaultAudioSink = output.modelData
                }
            }
        }
    }
}
