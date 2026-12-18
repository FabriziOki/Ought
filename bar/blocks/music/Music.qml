pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import "../../components"
import "../../../"

BarBlock {
    id: root
    visible: Pipewire.ready

    property PwNode sink: Pipewire.defaultAudioSink
    
    readonly property var activePlayer: Player.active

    onMiddleClicked: if (activePlayer?.canTogglePlaying) activePlayer.togglePlaying()
    onRightClicked: Player.showCava = !Player.showCava

    property bool status: activePlayer?.playbackState === MprisPlaybackState.Playing
    
    property string currentPlayer: (activePlayer?.identity ?? "").toLowerCase()

    // Outer, inner
    readonly property var circleColors: {
        if (currentPlayer.includes("spotify")) return ["#79740e", "#98971a"]
        if (currentPlayer.includes("zen") || currentPlayer.includes("firefox")) return ["#af3a03", "#d65d0e"]
        return ["#665c54", "#928374"]
    }

    property int fps: 20
    property real time: 0

    // Frozen when paused or on battery
    Timer {
        interval: 1000 / root.fps
        repeat: true
        running: root.status && !UPower.onBattery
        onTriggered: root.time += interval / 1000
    }

    content: Row {
        spacing: 0

        // Right-click toggles
        Item {
            id: cava
            anchors.verticalCenter: parent.verticalCenter
            width: Player.showCava && !bars.missing ? Theme.get.scaled(78) : 0
            height: Theme.get.scaled(16)
            clip: true
            Behavior on width { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

            CavaBars {
                id: bars
                anchors.right: parent.right
                width: Theme.get.scaled(78) 
                height: parent.height
                // Only while playing, the bar redraws for every frame
                running: Player.showCava && root.status
                visible: cava.width > 0
                color: root.circleColors[1]
                opacity: root.status ? 1 : 0.4
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }
        }

        Item {
        implicitWidth: 36
        implicitHeight: 36

        Item {
            anchors.centerIn: parent
            width: Theme.get.scaled(38)
            height: width
            opacity: root.status ? 1 : root.activePlayer ? 0.33 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }

            // WavyCircle {
            //     width: parent.width
            //     time: root.time
            //     fillColor: root.circleColors[0]
            //     waves: 9
            //     baseRadius: Theme.get.scaled(15)
            //     minAmplitude: 0.75
            //     maxAmplitude: 1.5
            //     spinDuration: 10000
            //     Behavior on fillColor { ColorAnimation { duration: 200 } }
            // }

            // WavyCircle {
            //     width: parent.width
            //     time: root.time
            //     fillColor: root.circleColors[1]
            //     waves: 9
            //     baseRadius: Theme.get.scaled(12)
            //     minAmplitude: 0.75
            //     maxAmplitude: 1.5
            //     spinDuration: 7500
            //     Behavior on fillColor { ColorAnimation { duration: 200 } }
            // }
        }

        Image{
            anchors.centerIn: parent
            sourceSize: Qt.size(Theme.get.scaled(20), Theme.get.scaled(20))
            fillMode: Image.PreserveAspectFit
            smooth: true
            source: Theme.get.icon("devices/symbolic", "media-cdrom-audio-symbolic")
            opacity: {
                if(root.status || root.activePlayer)
                    return 1  
                if(!root.status)
                    return 0.33
            } 
            Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        }

    }
    }
}
