pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Qt5Compat.GraphicalEffects
import "../../../"

Item {
    id: root

    required property Item wrapper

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

    implicitWidth:  400
    implicitHeight: activePlayer ? 180 : 150

    Behavior on implicitHeight {
        NumberAnimation {
            duration: 200
            easing.type: Easing.OutCubic
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.activePlayer?.playbackState === MprisPlaybackState.Playing
        onTriggered: root.activePlayer?.positionChanged()
    }

    function formatTime(s: real): string {
        const m = Math.floor(s / 60)
        return `${m}:${String(Math.floor(s % 60)).padStart(2, "0")}`
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        // Art and info
        RowLayout {
            Layout.fillWidth: true
            spacing: 15

            Image {
                id: albumArt
                Layout.preferredWidth: 120
                Layout.preferredHeight: 120
                source: root.activePlayer?.trackArtUrl ?? ""
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                cache: true
                asynchronous: true
                sourceSize: Qt.size(480, 480)
                opacity: status === Image.Ready ? 1.0 : 0.0
                Behavior on opacity { 
                    NumberAnimation { duration: 250; easing.type: Easing.InOutQuad } 
                }

                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: albumArt.width
                        height: albumArt.height
                        radius: 10
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: Theme.get.popupItemBgOnColor
                    radius: 10
                    z: -1
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                MarqueeText {
                    text: root.activePlayer?.trackTitle ?? "No Music Playing"
                    color: "#ebdbb2"
                    font.pixelSize: 20
                    font.family: Theme.get.fontFamily
                    Layout.fillWidth: true
                    font.weight: 600
                }


                MarqueeText {
                    text: root.activePlayer?.trackArtists  ?? ""
                    color: "#d5c4a1"
                    font.pixelSize: 18
                    font.family: Theme.get.fontFamily
                    Layout.fillWidth: true
                    font.weight: 200
                }

                Item {
                    Layout.topMargin: 25
                }

                // Player name
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 5

                    Image {
                        source: {
                            if (!root.activePlayer) return Theme.get.icon("actions/24", "question")
                            if (root.activePlayer.identity === "Spotify")           return Theme.get.icon("panel/24", "spotify-indicator")
                            if (root.activePlayer.identity.includes("zen"))         return Theme.get.icon("actions/24", "web-browser")
                            return Theme.get.icon("actions/24", "question")
                        }
                        sourceSize: Qt.size(20, 20)
                    }

                    Text {
                        text: root.activePlayer?.identity ?? "Unknown Player"
                        color: "#ebdbb2"
                        font.pixelSize: 14
                        font.family: Theme.get.fontFamily
                        font.weight: 200
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }

                // Controls
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 5
                    spacing: 15

                    MouseArea {
                        Layout.preferredWidth: 28; Layout.preferredHeight: 28
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activePlayer?.previous()
                        
                        HoverHandler { id: prevHover }
                        
                        Image { 
                            anchors.fill: parent
                            source: Theme.get.icon("actions/24", "go-previous")
                            opacity: prevHover.hovered ? 1.0 : 0.5
                            scale: prevHover.hovered ? 1.2 : 1.0
                            
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                            Behavior on scale   { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                        }
                    }

                    MouseArea {
                        Layout.preferredWidth: 28; Layout.preferredHeight: 28
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activePlayer?.seek(-5)
                        
                        HoverHandler { id: seekBackHover }
                        
                        Image { 
                            anchors.fill: parent
                            source: Theme.get.icon("actions/24", "media-seek-backward")
                            opacity: seekBackHover.hovered ? 1.0 : 0.5
                            scale: seekBackHover.hovered ? 1.2 : 1.0
                            
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                            Behavior on scale   { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                        }
                    }

                    MouseArea {
                        Layout.preferredWidth: 28; Layout.preferredHeight: 28
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activePlayer?.togglePlaying()
                        
                        HoverHandler { id: playHover }
                        
                        Image {
                            anchors.fill: parent
                            source: (root.activePlayer?.isPlaying ?? false)
                                ? Theme.get.icon("actions/24", "media-playback-pause")
                                : Theme.get.icon("actions/24", "media-play")
                            opacity: playHover.hovered ? 1.0 : 0.5
                            scale: playHover.hovered ? 1.2 : 1.0
                            
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                            Behavior on scale   { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                        }
                    }

                    MouseArea {
                        Layout.preferredWidth: 28; Layout.preferredHeight: 28
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activePlayer?.seek(5)
                        
                        HoverHandler { id: seekFwdHover }
                        
                        Image { 
                            anchors.fill: parent
                            source: Theme.get.icon("actions/24", "media-seek-forward")
                            opacity: seekFwdHover.hovered ? 1.0 : 0.5
                            scale: seekFwdHover.hovered ? 1.2 : 1.0
                            
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                            Behavior on scale   { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                        }
                    }

                    MouseArea {
                        Layout.preferredWidth: 28; Layout.preferredHeight: 28
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activePlayer?.next()
                        
                        HoverHandler { id: nextHover }
                        
                        Image {
                            anchors.fill: parent
                            source: Theme.get.icon("actions/24", "go-next")
                            opacity: nextHover.hovered ? 1.0 : 0.5
                            scale: nextHover.hovered ? 1.2 : 1.0
                            
                            Behavior on opacity { NumberAnimation { duration: 150 } }
                            Behavior on scale   { NumberAnimation { duration: 150; easing.type: Easing.OutBack } }
                        }
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8
        
            Text {
                text: root.formatTime(root.activePlayer?.position ?? 0)
                color: "#a89984"
                font.family: Theme.get.fontFamily
                font.pixelSize: 14
            }
        
            Slider {
                Layout.fillWidth: true
                from:  0
                to:    root.activePlayer?.length ?? 1
                value: root.activePlayer?.position ?? 0
                
                onMoved: {
                    if (root.activePlayer?.canSeek)
                        root.activePlayer.position = value
                }        

                background: Rectangle {
                    x: parent.leftPadding
                    y: parent.topPadding + parent.availableHeight / 2 - height / 2
                    width: parent.availableWidth
                    implicitWidth: 200; implicitHeight: 4
                    height: parent.hovered ? 6 : 4
                    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    radius: height / 2
                    color: Theme.get.progressBarBg
                    opacity: (root.activePlayer) ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        
                    Rectangle {
                        width: parent.parent.visualPosition * parent.width
                        height: parent.height
                        radius: parent.radius
                        color: "#928374"
                    }
                }
        
                handle: Rectangle {
                    x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                    y: parent.topPadding + parent.availableHeight / 2 - height / 2
                    implicitWidth:  parent.hovered ? 14 : 0
                    implicitHeight: parent.hovered ? 14 : 0
                    radius: 7
                    color: "#ebdbb2"
                    opacity: (root.activePlayer) ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    Behavior on implicitWidth  { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    Behavior on implicitHeight { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                }
            }
        
            Text {
                text: root.formatTime(Math.max(0, (root.activePlayer?.length ?? 0) - (root.activePlayer?.position ?? 0)))
                color: "#a89984"
                font.family: Theme.get.fontFamily
                font.pixelSize: 14
            }
        }
    }

    // Scrolling text
    component MarqueeText: Item {
        id: container
        
        property alias text: mainText.text
        property alias color: mainText.color
        property alias font: mainText.font
        
        implicitHeight: mainText.implicitHeight
        
        clip: true 

        readonly property real overflow: Math.max(0, mainText.implicitWidth - width)
        onOverflowChanged: mainText.x = 0  // Reset on new track

        Text {
            id: mainText
            
            SequentialAnimation on x {
                loops: Animation.Infinite
                running: container.overflow > 0 && container.width > 0

                PauseAnimation { duration: 2000 }
                
                NumberAnimation {
                    to: container.width - mainText.implicitWidth
                    duration: container.overflow * 30
                    easing.type: Easing.InOutQuad
                }
                
                PauseAnimation { duration: 2000 }
                
                NumberAnimation {
                    to: 0
                    duration: container.overflow * 30
                    easing.type: Easing.InOutQuad
                }
            }
        }
    }

    PwObjectTracker { objects: [root.sink] }
}
