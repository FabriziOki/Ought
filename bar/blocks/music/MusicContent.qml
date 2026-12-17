pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Qt5Compat.GraphicalEffects
import "../../components"
import "../../../"

Item {
    id: root

    required property Item wrapper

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

    readonly property string artUrl: activePlayer?.trackArtUrl ?? ""
    readonly property string playerName: activePlayer?.identity ?? ""
    readonly property string playerIcon: {
        const name = playerName.toLowerCase()
        if (name.includes("spotify")) return Theme.get.icon("panel/24", "spotify-indicator")
        if (name.includes("zen") || name.includes("firefox")) return Theme.get.icon("actions/24", "web-browser")
        return Theme.get.icon("actions/24", "speaker")
    }

    implicitWidth: activePlayer ? 380 : 200
    implicitHeight: activePlayer ? layout.implicitHeight + Theme.get.popupPadding * 2 : 52

    function formatTime(s: real): string {
        const m = Math.floor(s / 60)
        return `${m}:${String(Math.floor(s % 60)).padStart(2, "0")}`
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.activePlayer?.isPlaying ?? false
        onTriggered: root.activePlayer?.positionChanged()
    }

    // Blurred cover
    Item {
        anchors.centerIn: parent
        width: root.width
        height: Math.min(root.height, root.wrapper.height)
        visible: root.activePlayer !== null
        opacity: cover.status === Image.Ready ? 0.4 : 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: root.width
                height: root.height
                bottomLeftRadius: 12
                bottomRightRadius: 12
                // Fade into the bar
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 0.7; color: "black" }
                }
            }
        }

        MultiEffect {
            anchors.fill: parent
            source: cover
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: 64
            brightness: -0.4
        }
    }

    Image {
        id: cover
        anchors.fill: parent
        visible: false
        source: root.artUrl
        asynchronous: true
        sourceSize: Qt.size(480, 480)
        fillMode: Image.PreserveAspectCrop
    }

    Text {
        anchors.centerIn: parent
        visible: !root.activePlayer
        text: "Nothing playing"
        color: Theme.get.textMuted
        font.family: Theme.get.fontFamily
        font.pixelSize: Theme.get.bodySize
    }

    ColumnLayout {
        id: layout
        anchors.fill: parent
        anchors.margins: Theme.get.popupPadding
        visible: root.activePlayer !== null
        spacing: Theme.get.popupGap

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            // Cover
            Rectangle {
                Layout.preferredWidth: 116
                Layout.preferredHeight: 116
                radius: Theme.get.cardRadius
                color: Theme.get.popupItemBgOnColor

                Image {
                    anchors.centerIn: parent
                    visible: art.status !== Image.Ready
                    source: root.playerIcon
                    sourceSize: Qt.size(40, 40)
                    opacity: 0.4
                }

                Image {
                    id: art
                    anchors.fill: parent
                    source: root.artUrl
                    asynchronous: true
                    mipmap: true
                    sourceSize: Qt.size(480, 480)
                    fillMode: Image.PreserveAspectCrop
                    opacity: status === Image.Ready ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 250 } }

                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle {
                            width: art.width
                            height: art.height
                            radius: Theme.get.cardRadius
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 2

                // Player
                RowLayout {
                    spacing: 5

                    Image {
                        source: root.playerIcon
                        sourceSize: Qt.size(14, 14)
                        opacity: 0.75
                    }
                    Caption {
                        Layout.fillWidth: true
                        text: root.playerName
                        elide: Text.ElideRight
                    }
                }

                MarqueeText {
                    Layout.fillWidth: true
                    text: root.activePlayer?.trackTitle || "Unknown title"
                    font.pixelSize: Theme.get.titleSize
                    font.weight: 700
                }

                MarqueeText {
                    Layout.fillWidth: true
                    text: root.activePlayer?.trackArtists ?? ""
                    color: Theme.get.textMuted
                    font.pixelSize: Theme.get.bodySize
                }

                Item { Layout.fillHeight: true }

                // Controls
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 6

                    IconButton {
                        source: Theme.get.icon("actions/24", "media-skip-backward")
                        enabled: root.activePlayer?.canGoPrevious ?? false
                        onClicked: root.activePlayer.previous()
                    }
                    IconButton {
                        source: Theme.get.icon("actions/24", "media-seek-backward")
                        enabled: root.activePlayer?.canSeek ?? false
                        onClicked: root.activePlayer.seek(-5)
                    }
                    IconButton {
                        implicitWidth: 42
                        implicitHeight: 42
                        filled: true
                        source: Theme.get.icon("actions/24", root.activePlayer?.isPlaying ? "media-playback-pause" : "media-playback-start")
                        enabled: root.activePlayer?.canTogglePlaying ?? false
                        onClicked: root.activePlayer.togglePlaying()
                    }
                    IconButton {
                        source: Theme.get.icon("actions/24", "media-seek-forward")
                        enabled: root.activePlayer?.canSeek ?? false
                        onClicked: root.activePlayer.seek(5)
                    }
                    IconButton {
                        source: Theme.get.icon("actions/24", "media-skip-forward")
                        enabled: root.activePlayer?.canGoNext ?? false
                        onClicked: root.activePlayer.next()
                    }
                }
            }
        }

        // Progress
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Caption { text: root.formatTime(root.activePlayer?.position ?? 0) }

            StyledSlider {
                Layout.fillWidth: true
                enabled: root.activePlayer?.canSeek ?? false
                to: Math.max(1, root.activePlayer?.length ?? 1)
                value: root.activePlayer?.position ?? 0
                onMoved: root.activePlayer.position = value
            }

            Caption { text: root.formatTime(root.activePlayer?.length ?? 0) }
        }
    }
}
