pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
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

    // Colors
    property string colorZenOut:     "#a0af3a03"
    property string colorZenIn:      "#a0d79921"
    property string colorSpotifyOut: "#79740e"
    property string colorSpotifyIn:  "#98971a"
    property string colorIdle:       "#928374"
    property string colorIdleDim:    "#665c54"


    content: Item {
        implicitWidth: 36
        implicitHeight: 36

        // WavyCircle {
        //     anchors.centerIn: parent
        //     width: 30; height: 30
        //     fillColor: {
        //         if (root.status && root.currentPlayer === "spotify")       return root.colorSpotifyOut
        //         if (root.status && root.currentPlayer.includes("zen")) return root.colorZenOut
        //         return root.colorIdleDim
        //     }
        //     Behavior on fillColor { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        //     waves: 9; waveAmplitude: 1; baseRadius: 15
        //     isSpinning: root.status; spinDuration: 10000
        //     opacity: {
        //         if(root.status)
        //             return 1  
        //         if(!root.status && Mpris.players.values.length)
        //             return 0.33
        //         if(!Mpris.players.values.length)
        //             return 0
        //     } 
        //     Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        //     isBreathing: root.status; minAmplitude: 0.75; maxAmplitude: 2; breathDuration: 1500
        // }

        // WavyCircle {
        //     anchors.centerIn: parent
        //     width: 30; height: 30
        //     fillColor: {
        //         if (root.status && root.currentPlayer === "spotify")       return root.colorSpotifyIn
        //         if (root.status && root.currentPlayer.includes("zen")) return root.colorZenIn
        //         return root.colorIdle
        //     }
        //     Behavior on fillColor { ColorAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        //     waves: 9; waveAmplitude: 1.5; baseRadius: 10
        //     isSpinning: root.status; spinDuration: 7500
        //     opacity: {
        //         if(root.status)
        //             return 1  
        //         if(!root.status && Mpris.players.values.length)
        //             return 0.33
        //         if(!Mpris.players.values.length)
        //             return 0
        //     } 
        //     Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.InOutQuad } }
        //     isBreathing: root.status; minAmplitude: 0.5; maxAmplitude: 3; breathDuration: 1500
        // }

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
