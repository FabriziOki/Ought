import QtQuick

Canvas {
    id: wavyCircle
    
    width: 100
    height: 100

    property color fillColor: "#fe8019"
    property int waves: 8
    property real waveAmplitude: 6
    property real baseRadius: 35

    // Rotation
    property bool isSpinning: false
    property int spinDuration: 2000
    property bool spinClockwise: true
    // Breathing
    property bool isBreathing: false
    property real minAmplitude: 2
    property real maxAmplitude: 8
    property int breathDuration: 1500

    SequentialAnimation on waveAmplitude {
        loops: Animation.Infinite
        running: wavyCircle.isBreathing
        
        paused: !wavyCircle.isBreathing

        NumberAnimation {
            to: wavyCircle.maxAmplitude
            duration: wavyCircle.breathDuration
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            to: wavyCircle.minAmplitude
            duration: wavyCircle.breathDuration
            easing.type: Easing.InOutSine
        }
    }

    transformOrigin: Item.Center

    RotationAnimation on rotation {
        loops: Animation.Infinite
        from: 0
        to: wavyCircle.spinClockwise ? 360 : -360 
        duration: wavyCircle.spinDuration
        
        running: true
        paused: !wavyCircle.isSpinning
    }
    onWavesChanged: requestPaint()
    onWaveAmplitudeChanged: requestPaint()
    onBaseRadiusChanged: requestPaint()
    onFillColorChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        var cx = width / 2;
        var cy = height / 2;

        ctx.reset();
        ctx.fillStyle = fillColor;
        ctx.beginPath();

        var steps = 360; 
        
        for (var i = 0; i <= steps; i++) {
            var angle = (i * 2 * Math.PI) / steps;
            
            var currentRadius = baseRadius + (waveAmplitude * Math.sin(waves * angle));
            
            var px = cx + currentRadius * Math.cos(angle);
            var py = cy + currentRadius * Math.sin(angle);

            if (i === 0) {
                ctx.moveTo(px, py);
            } else {
                ctx.lineTo(px, py);
            }
        }

        ctx.closePath();
        ctx.fill();
    }
}
