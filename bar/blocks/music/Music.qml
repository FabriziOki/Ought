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
    
    property var activePlayer: {
        const players = Mpris.players.values;
        if (players.length === 0) return null;

        const isSpotify = (p) => p.identity.toLowerCase().includes("spotify");
        const isZen = (p) => p.identity.toLowerCase().includes("zen") || p.identity.toLowerCase().includes("firefox");

        // Playing: Spotify, Zen, any
        let player = players.find(p => p.playbackState === MprisPlaybackState.Playing && isSpotify(p));
        if (player) return player;

        player = players.find(p => p.playbackState === MprisPlaybackState.Playing && isZen(p));
        if (player) return player;

        player = players.find(p => p.playbackState === MprisPlaybackState.Playing);
        if (player) return player;

        // Paused: same order
        player = players.find(p => isSpotify(p));
        if (player) return player;
        
        player = players.find(p => isZen(p));
        if (player) return player;

        return players[0];
    }    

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

    content: Item {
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

        // Text {
        //     anchors.centerIn: parent
        //     text: ""
        //     color: "#ebdbb2"
        //     font.pixelSize: {
        //         if(!root.activePlayer)
        //             return 18
        //         return 14
        //     }
        //     Behavior on font.pixelSize { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        //     font.family: "JetBrainsMono Nerd Font"
        //     opacity: {
        //         if(root.status || root.activePlayer)
        //             return 1  
        //         if(!root.status)
        //             return 0.33
        //     } 
        //     Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        // }
    }
}
