import QtQuick
import Quickshell
import "../../"

Item {
    id: loadingSpinner
    width: 24
    height: 24
    
    implicitWidth: 24
    implicitHeight: 24

    property int currentFrame: 1
    property int frameCount: 11
    property bool running: true
    
    // ms per frame
    property int frameInterval: 60 

    // Preload frames
    Repeater {
        model: loadingSpinner.frameCount
        
        Image {
            anchors.fill: parent
                                    
            source: {
                let frameNum = index + 1; 
                
                let pad = frameNum < 10 ? "0" : ""; 
                
                return Theme.get.icon("animations/24", "nm-stage01-connecting" + pad + frameNum);
            }

            sourceSize: Qt.size(loadingSpinner.width, loadingSpinner.height)
            
            smooth: true
            antialiasing: true
            
            visible: loadingSpinner.currentFrame === index
        }
    }

    Timer {
        interval: loadingSpinner.frameInterval
        running: loadingSpinner.running
        repeat: true
        onTriggered: {
            loadingSpinner.currentFrame = (loadingSpinner.currentFrame + 1) % loadingSpinner.frameCount
        }
    }
}
