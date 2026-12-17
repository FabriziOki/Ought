pragma ComponentBehavior: Bound
import QtQuick
import "../../"

Item {
    id: nmConnecting
    implicitWidth: 24
    implicitHeight: 24

    property int currentFrame: 0
    property int framesPerStage: 11
    property int stages: 3
    property int totalFrames: framesPerStage * stages
    
    property bool running: true
    property int frameInterval: 60 

    // Stages
    Repeater {
        model: nmConnecting.stages
        
        delegate: Item {
            id: stageItem
            anchors.fill: parent
            required property int index
            
            property string stageStr: "0" + (index + 1)

            // Frames
            Repeater {
                model: nmConnecting.framesPerStage
                
                delegate: Image {
                    required property int index
                    anchors.fill: parent
                                   
                    source: {
                        let frameNum = index + 1;
                        let padFrame = frameNum < 10 ? "0" : ""; 
                        
                        return Theme.get.icon("panel/24", "nm-stage" + stageItem.stageStr + "-connecting" + padFrame + frameNum);
                    }

                    sourceSize: Qt.size(nmConnecting.width, nmConnecting.height)
                    smooth: true
                    antialiasing: true
                    
                    visible: nmConnecting.currentFrame === (stageItem.index * nmConnecting.framesPerStage + index)
                }
            }
        }
    }

    Timer {
        interval: nmConnecting.frameInterval
        running: nmConnecting.running
        repeat: true
        onTriggered: {
            nmConnecting.currentFrame = (nmConnecting.currentFrame + 1) % nmConnecting.totalFrames
        }
    }
}
