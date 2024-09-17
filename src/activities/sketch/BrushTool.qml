/* GCompris - FoldablePanel.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: brushTool
    property Item selectedMode: roundBrush // NOTE init default value on start
    property var lastPoint
    property var midPoint
    property var currentPoint
    property real fullCircle: 2 * Math.PI

    property alias roundBrush: roundBrush
    property alias fillBrush: fillBrush
    property alias airBrush: airBrush
    property alias sketchBrush: sketchBrush
    property alias sprayBrush: sprayBrush
    property alias circlesBrush: circlesBrush
    property var pattern

    onSelectedModeChanged: {
        if(tempCanvas.ctx)
            selectedMode.modeInit()
    }

    // functions used in modes
    function savePoint() {
        return { x: canvasInput.mouseX, y: canvasInput.mouseY }
    }

    function midPointBtw(p1, p2) {
        return {
            x: (p1.x + p2.x) * 0.5,
            y: (p1.y + p2.y) * 0.5
        };
    }

    function getRandomInt(min, max) {
        return Math.floor(Math.random() * (max - min + 1)) + min;
    }

    // functions for init
    function resetPoints() {
        lastPoint = midPoint = currentPoint = { x: -1, y: -1 }
    }

    function init() {
        resetPoints()
        selectedMode.modeInit()
    }

    function defaultModeInit() {
        processTimer.interval = selectedMode.timerInterval
        tempCanvas.opacity = selectedMode.actualBrushOpacity
        tempCanvas.ctx.globalCompositeOperation = "source-over"
        tempCanvas.ctx.lineCap = tempCanvas.ctx.lineJoin = "round"
        tempCanvas.ctx.strokeStyle = tempCanvas.ctx.fillStyle = items.foregroundColor
        tempCanvas.ctx.globalAlpha = 1
    }

    // default functions used in most modes
    function defaultModeStart() {
        brushTool.currentPoint = savePoint()
        tempCanvas.ctx.beginPath()
        tempCanvas.ctx.arc(brushTool.currentPoint.x, brushTool.currentPoint.y, selectedMode.radiusSize, 0, brushTool.fullCircle)
        tempCanvas.ctx.fill()
        tempCanvas.requestPaint()
        tempCanvas.ctx.moveTo(brushTool.currentPoint.x, brushTool.currentPoint.y)
        tempCanvas.ctx.beginPath()
    }

    // Using quadraticCurveTo using midPoint instead of simple lineTo avoids broken/angular curves on fast lines, especially on mobile.
    function defaultModeProcess() {
        if(canvasInput.brushMoved) {
            brushTool.lastPoint = brushTool.currentPoint
            brushTool.currentPoint = savePoint()
            brushTool.midPoint = midPointBtw(brushTool.lastPoint, brushTool.currentPoint)
            tempCanvas.ctx.clearRect(0, 0, tempCanvas.width, tempCanvas.height)
            tempCanvas.ctx.quadraticCurveTo(brushTool.lastPoint.x, brushTool.lastPoint.y, brushTool.midPoint.x, brushTool.midPoint.y)
            tempCanvas.ctx.stroke()
            tempCanvas.requestPaint()
        }
    }

    function defaultModeStop() {
        processTimer.stop()
        resetPoints()
        tempCanvas.paintActionFinished()
    }

    // All brush presets, one item for each
    Item {
        id: roundBrush
        // note: brushSize range between 1 and 100
        // NOTE: if changing values, don't forget to also change initial values in BrushToolSettings !!!
        property real brushOpacity: 0.5
        property real defaultBrushOpacity: 0.5
        property real brushSize: 5
        property real defaultBrushSize: 5
        property int minBrushSize: 1
        property int maxBrushSize: 100
        property int sizeSliderStepSize: 1
        property real radiusSize: actualBrushSize * 0.5
        property int timerInterval: 33
        property int brushPattern: 0
        property int defaultBrushPattern: 0

        // eraserMode
        property real eraserBrushOpacity: 1
        property real defaultEraserBrushOpacity: 1
        property real eraserBrushSize: 10
        property real defaultEraserBrushSize: 10
        property var eraserPattern: 0
        property int defaultEraserPattern: 0

        property real actualBrushOpacity: items.eraserMode ? eraserBrushOpacity : brushOpacity
        property real actualBrushSize: (items.eraserMode ? eraserBrushSize : brushSize) / items.devicePixelRatio
        property int actualPattern: items.eraserMode ? eraserPattern : brushPattern

        function modeInit() {
            tempCanvas.ctx.lineWidth = actualBrushSize
            brushTool.defaultModeInit()
            if(actualPattern > 0) {
                brushTool.pattern = tempCanvas.ctx.createPattern(items.foregroundColor, items.patternList[selectedMode.actualPattern])
                tempCanvas.ctx.strokeStyle = tempCanvas.ctx.fillStyle = brushTool.pattern
            }
        }

        function start() {
            brushTool.defaultModeStart()
            processTimer.restart()
        }

        function process() {
            brushTool.defaultModeProcess()
        }

        function stop() {
            brushTool.defaultModeStop()
        }
    }

    Item {
        id: fillBrush

        property real brushOpacity: 0.5
        property real defaultBrushOpacity: 0.5
        property real brushSize: 1
        property real defaultBrushSize: 1
        property real minBrushSize: 1
        property real maxBrushSize: 5
        property int sizeSliderStepSize: 1
        property real radiusSize: brushSize * 0.5
        property int timerInterval: 33
        property int brushPattern: 0
        property int defaultBrushPattern: 0

        // eraserMode
        property real eraserBrushOpacity: 1
        property real defaultEraserBrushOpacity: 1
        property real eraserBrushSize: 1
        property real defaultEraserBrushSize: 1
        property int eraserPattern: 0
        property int defaultEraserPattern: 0

        property real actualBrushOpacity: items.eraserMode ? eraserBrushOpacity : brushOpacity
        property real actualBrushSize: (items.eraserMode ? eraserBrushSize : brushSize) / items.devicePixelRatio
        property int actualPattern: items.eraserMode ? eraserPattern : brushPattern

        function modeInit() {
            tempCanvas.ctx.lineWidth = actualBrushSize
            brushTool.defaultModeInit()
            if(actualPattern > 0) {
                brushTool.pattern = tempCanvas.ctx.createPattern(items.foregroundColor, items.patternList[selectedMode.actualPattern])
            }
        }

        function start() {
            brushTool.defaultModeStart()
            processTimer.restart()
        }

        function process() {
            brushTool.defaultModeProcess()
        }

        function stop() {
            if(actualPattern > 0) {
                tempCanvas.ctx.strokeStyle = tempCanvas.ctx.fillStyle = brushTool.pattern
                tempCanvas.ctx.clearRect(0, 0, tempCanvas.width, tempCanvas.height)
                tempCanvas.ctx.stroke()
                tempCanvas.ctx.fill()
                tempCanvas.ctx.strokeStyle = tempCanvas.ctx.fillStyle = items.foregroundColor
            } else {
                tempCanvas.ctx.fill()
            }
            tempCanvas.requestPaint()
            brushTool.defaultModeStop()
        }
    }

    Item {
        id: airBrush
        // note: brushSize range between 10 and 300
        property real brushOpacity: 0.5
        property real defaultBrushOpacity: 0.5
        property real brushSize: 150
        property real defaultBrushSize: 150
        property real minBrushSize: 10
        property real maxBrushSize: 300
        property int sizeSliderStepSize: 10
        property real radiusSize: actualBrushSize * 0.5
        property int timerInterval: 330 / (items.eraserMode ? eraserSpeed : speed)
        property int speed: 6
        property int defaultSpeed: 6
        property real density: (items.eraserMode ? eraserDensity : brushDensity) * 0.1
        property int brushDensity: 5
        property int defaultBrushDensity: 5

        // eraserMode
        property real eraserBrushOpacity: 1
        property real defaultEraserBrushOpacity: 1
        property real eraserBrushSize: 150
        property real defaultEraserBrushSize: 150
        property int eraserSpeed: 6
        property int defaultEraserSpeed: 6
        property int eraserDensity: 10
        property int defaultEraserDensity: 10

        property real actualBrushOpacity: items.eraserMode ? eraserBrushOpacity : brushOpacity
        property real actualBrushSize: (items.eraserMode ? eraserBrushSize : brushSize) / items.devicePixelRatio

        function drawRadialGradient() {
            brushTool.currentPoint = brushTool.savePoint()
            var gradient = tempCanvas.ctx.createRadialGradient(brushTool.currentPoint.x, brushTool.currentPoint.y, 1, brushTool.currentPoint.x,                                                                       brushTool.currentPoint.y, radiusSize)
            gradient.addColorStop(0, items.colorStop1)
            gradient.addColorStop(1, items.colorStop2)
            tempCanvas.ctx.fillStyle = gradient;
            tempCanvas.ctx.fillRect(brushTool.currentPoint.x - radiusSize, brushTool.currentPoint.y - radiusSize, actualBrushSize, actualBrushSize)
            tempCanvas.requestPaint()
        }

        function modeInit() {
            console.log("airbrush modeInit " + density)
            // tempCanvas.ctx.lineWidth = brushTool.toolSize
            brushTool.defaultModeInit()
            processTimer.interval = timerInterval
            items.colorStop1 = items.foregroundColor
            items.colorStop1.a = density
            items.colorStop2 = items.foregroundColor
            items.colorStop2.a = 0
        }

        function start() {
            drawRadialGradient();
            processTimer.restart()
        }

        function process() {
            drawRadialGradient();
        }

        function stop() {
            brushTool.defaultModeStop()
        }
    }

    Item {
        id: sketchBrush
        // note: brushSize range between 1 and 10
        property var connectedPoints: []
        property int distance: 1000 * actualBrushSize

        property real brushOpacity: 0.5
        property real defaultBrushOpacity: 0.5
        property real brushSize: 2
        property real defaultBrushSize: 2
        property real minBrushSize: 1
        property real maxBrushSize: 10
        property int sizeSliderStepSize: 1
        property real radiusSize: actualBrushSize * 0.5
        property int timerInterval: 15
        property real density: (items.eraserMode ? eraserDensity : brushDensity) * 0.01
        property int brushDensity: 5
        property int defaultBrushDensity: 5

        // eraserMode
        property real eraserBrushOpacity: 1
        property real defaultEraserBrushOpacity: 1
        property real eraserBrushSize: 2
        property real defaultEraserBrushSize: 2
        property int eraserDensity: 10
        property int defaultEraserDensity: 10

        property real actualBrushOpacity: items.eraserMode ? eraserBrushOpacity : brushOpacity
        property real actualBrushSize: (items.eraserMode ? eraserBrushSize : brushSize) / items.devicePixelRatio

        function modeInit() {
            tempCanvas.ctx.lineWidth = actualBrushSize
            brushTool.defaultModeInit()
            tempCanvas.ctx.globalAlpha = density
            connectedPoints = []
        }

        function start() {
            brushTool.defaultModeStart()
            connectedPoints.push(brushTool.savePoint())
            processTimer.restart()
        }

        /*
         * Sketch Brush concept based on Harmony project https://github.com/mrdoob/harmony/
         */

        function process() {
            var newPoint = brushTool.savePoint()

            if(newPoint.x == connectedPoints[connectedPoints.length - 1].x && newPoint.y == connectedPoints[connectedPoints.length - 1].y ) {
                return
            }

            connectedPoints.push(brushTool.savePoint())

            var p1 = connectedPoints[connectedPoints.length - 1]
            var p2 = connectedPoints[connectedPoints.length - 2]

            if(!p1 || !p2) {
                return
            }

            tempCanvas.ctx.beginPath();
            tempCanvas.ctx.moveTo(p2.x, p2.y);
            tempCanvas.ctx.lineTo(p1.x, p1.y);
            tempCanvas.ctx.stroke();

            for (var i = 0; i < connectedPoints.length; i++)
            {
                var dx = connectedPoints[i].x - p1.x;
                var dy = connectedPoints[i].y - p1.y;
                var d = dx * dx + dy * dy;

                if (d < 4000 && Math.random() > (d / 2000))
                {
                    tempCanvas.ctx.beginPath();
                    tempCanvas.ctx.moveTo( p1.x + (dx * 0.3), p1.y + (dy * 0.3));
                    tempCanvas.ctx.lineTo( connectedPoints[i].x - (dx * 0.3), connectedPoints[i].y - (dy * 0.3));
                    tempCanvas.ctx.stroke();
                }
            }

            tempCanvas.requestPaint()
        }

        // function process() {
        //     connectedPoints.push(brushTool.savePoint())
        //
        //     var p1 = connectedPoints[connectedPoints.length - 1]
        //     var p2 = connectedPoints[connectedPoints.length - 2]
        //
        //     if(!p1 || !p2) {
        //         return
        //     }
        //
        //     tempCanvas.ctx.beginPath()
        //     tempCanvas.ctx.moveTo(p2.x, p2.y)
        //     tempCanvas.ctx.lineTo(p1.x, p1.y)
        //     tempCanvas.ctx.stroke()
        //
        //     for(var i = 0; i < connectedPoints.length; i++) {
        //         var dx = connectedPoints[i].x - connectedPoints[connectedPoints.length-1].x;
        //         var dy = connectedPoints[i].y - connectedPoints[connectedPoints.length-1].y;
        //         var d = dx * dx + dy * dy;
        //
        //         if(d < distance) {
        //             tempCanvas.ctx.beginPath();
        //             tempCanvas.ctx.moveTo(connectedPoints[connectedPoints.length-1].x + (dx * 0.1),
        //                                     connectedPoints[connectedPoints.length-1].y + (dy * 0.1));
        //             tempCanvas.ctx.lineTo(connectedPoints[i].x - (dx * 0.1),
        //                                     connectedPoints[i].y - (dy * 0.1));
        //             tempCanvas.ctx.stroke();
        //         }
        //     }
        //     tempCanvas.requestPaint()
        // }

        function stop() {
            connectedPoints = []
            brushTool.defaultModeStop()
        }
    }

    Item {
        id: sprayBrush
        // settings: brush size, opacity, speed, circles (dots) size
        // note: brushSize range between 10 and 300 (actual radius is * 2...)
        property real brushOpacity: 0.5
        property real defaultBrushOpacity: 0.5
        property real brushSize: 150
        property real defaultBrushSize: 150
        property real minBrushSize: 10
        property real maxBrushSize: 300
        property int sizeSliderStepSize: 10
        property real radiusSize: actualBrushSize * 0.5
        property int timerInterval: 330 / (items.eraserMode ? eraserSpeed : speed)
        property int speed: 5
        property int defaultSpeed: 5
        property int dotsSize: 3
        property int defaultDotsSize: 3

        // eraserMode
        property real eraserBrushOpacity: 1
        property real defaultEraserBrushOpacity: 1
        property real eraserBrushSize: 150
        property real defaultEraserBrushSize: 150
        property int eraserSpeed: 5
        property int defaultEraserSpeed: 5
        property int eraserDotsSize: 3
        property int defaultEraserDotsSize: 3

        property real actualBrushOpacity: items.eraserMode ? eraserBrushOpacity : brushOpacity
        property real actualBrushSize: (items.eraserMode ? eraserBrushSize : brushSize) / items.devicePixelRatio
        property real actualDotsSize: (items.eraserMode ? eraserDotsSize : dotsSize) / items.devicePixelRatio

        property int numberOfParticles: (actualBrushSize * actualBrushSize) / 100
        property real dotsRadius: actualDotsSize * 0.5
        property real pixelSize: 1 / items.devicePixelRatio
        property real toolSizeSquare: Math.pow(actualBrushSize, 2)

        function sprayPixels() {
            brushTool.currentPoint = brushTool.savePoint()
            for(var i = numberOfParticles; i--; i > 0) {
                var radius = actualBrushSize
                var offsetX = brushTool.getRandomInt(-radius, radius);
                var offsetY = brushTool.getRandomInt(-radius, radius);
                if(Math.pow(offsetX, 2) + Math.pow(offsetY, 2) <= toolSizeSquare) {
                    tempCanvas.ctx.fillRect(brushTool.currentPoint.x + offsetX, brushTool.currentPoint.y + offsetY, pixelSize, pixelSize);
                }
            }
            tempCanvas.requestPaint()
        }

        function sprayCircles() {
            brushTool.currentPoint = brushTool.savePoint()
            tempCanvas.ctx.beginPath()
            for(var i = numberOfParticles; i--; i > 0) {
                var radius = actualBrushSize
                var offsetX = brushTool.getRandomInt(-radius, radius);
                var offsetY = brushTool.getRandomInt(-radius, radius);
                if(Math.pow(offsetX, 2) + Math.pow(offsetY, 2) <= toolSizeSquare) {
                    tempCanvas.ctx.roundedRect(brushTool.currentPoint.x + offsetX, brushTool.currentPoint.y + offsetY, actualDotsSize, actualDotsSize, dotsRadius, dotsRadius);
                }
            }
            tempCanvas.ctx.fill()
            tempCanvas.requestPaint()
        }

        function modeInit() {
            // tempCanvas.ctx.lineWidth = actualBrushSize
            brushTool.defaultModeInit()
            processTimer.interval = timerInterval
        }

        function start() {
            process()
            processTimer.restart()
        }

        function process() {
            if(actualDotsSize > 1){
                sprayCircles()
            } else {
                sprayPixels()
            }
        }

        function stop() {
            brushTool.defaultModeStop()
        }
    }

    Item {
        id: circlesBrush
        // note: toolSize range between 5 and 150
        property real brushOpacity: 0.5
        property real defaultBrushOpacity: 0.5
        property real brushSize: 50
        property real defaultBrushSize: 50
        property int minBrushSize: 5
        property int maxBrushSize: 150
        property int sizeSliderStepSize: 5
        property real radiusSize: actualBrushSize * 0.5
        property int timerInterval: 330 / (items.eraserMode ? eraserSpeed : speed)
        property int speed: 10
        property int defaultSpeed: 10

        // eraserMode
        property real eraserBrushOpacity: 1
        property real defaultEraserBrushOpacity: 1
        property real eraserBrushSize: 50
        property real defaultEraserBrushSize: 50
        property int eraserSpeed: 10
        property int defaultEraserSpeed: 10

        property real actualBrushOpacity: items.eraserMode ? eraserBrushOpacity : brushOpacity
        property real actualBrushSize: (items.eraserMode ? eraserBrushSize : brushSize) / items.devicePixelRatio

        function drawCircle() {
            brushTool.currentPoint = brushTool.savePoint()
            tempCanvas.ctx.beginPath()
            tempCanvas.ctx.arc(brushTool.currentPoint.x, brushTool.currentPoint.y, radiusSize, 0, brushTool.fullCircle)
            tempCanvas.ctx.fill()
            tempCanvas.ctx.stroke()
            tempCanvas.requestPaint()
        }

        function modeInit() {
            tempCanvas.ctx.lineWidth = 1.5 / items.devicePixelRatio
            processTimer.interval = timerInterval
            tempCanvas.ctx.globalCompositeOperation = "source-over"
            tempCanvas.ctx.lineCap = tempCanvas.ctx.lineJoin = "round"
            tempCanvas.ctx.strokeStyle = Qt.rgba(1,1,1,1)
            tempCanvas.ctx.fillStyle = items.foregroundColor
            tempCanvas.ctx.globalAlpha = actualBrushOpacity
            tempCanvas.opacity = selectedMode.actualBrushOpacity
        }

        function start() {
            processTimer.restart()
        }

        function process() {
            drawCircle()
        }

        function stop() {
            brushTool.defaultModeStop()
        }
    }
}
