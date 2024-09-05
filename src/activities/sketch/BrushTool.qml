/* GCompris - FoldablePanel.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import GCompris 1.0

import "../../core"
import "qrc:/gcompris/src/core/core.js" as Core

Item {
    id: brushTool
    property Item selectedMode: roundBrush
    property var lastPoint
    property var midPoint
    property var currentPoint

    property real toolOpacity: 0.5
    property real toolSize: 5 / items.devicePixelRatio
    property real radiusSize: toolSize * 0.5
    property real fullCircle: 2 * Math.PI

    property int timerInterval: 33

    onSelectedModeChanged: {
        if(tempCanvas.ctx)
            selectedMode.modeInit()
    }

    onToolOpacityChanged: {
        tempCanvas.opacity = brushTool.toolOpacity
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
        tempCanvas.opacity = brushTool.toolOpacity
        resetPoints()
        selectedMode.modeInit()
    }

    function defaultModeInit() {
        processTimer.interval = brushTool.timerInterval
        tempCanvas.ctx.globalCompositeOperation = "source-over"
        tempCanvas.ctx.lineCap = tempCanvas.ctx.lineJoin = "round"
        tempCanvas.ctx.strokeStyle = tempCanvas.ctx.fillStyle = items.foregroundColor
        tempCanvas.ctx.globalAlpha = 1
    }

    // default functions used in most modes
    function defaultModeStart() {
        brushTool.currentPoint = savePoint()
        tempCanvas.ctx.beginPath()
        tempCanvas.ctx.arc(brushTool.currentPoint.x, brushTool.currentPoint.y, brushTool.radiusSize, 0, brushTool.fullCircle)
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
        // note: toolSize range between 1 and 50
        function modeInit() {
            brushTool.toolSize = 5 / items.devicePixelRatio  // TODO: Hardcoded for now...
            tempCanvas.ctx.lineWidth = brushTool.toolSize
            brushTool.defaultModeInit()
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
        // note: toolSize not used.
        function modeInit() {
            brushTool.toolSize = 1 / items.devicePixelRatio  // TODO: Hardcoded for now...
            tempCanvas.ctx.lineWidth = brushTool.toolSize
            brushTool.defaultModeInit()
        }

        function start() {
            brushTool.defaultModeStart()
            processTimer.restart()
        }

        function process() {
            brushTool.defaultModeProcess()
        }

        function stop() {
            tempCanvas.ctx.fill()
            tempCanvas.requestPaint()
            brushTool.defaultModeStop()
        }
    }

    Item {
        id: airBrush
        // note: toolSize range between 10 and 300 (?), toolOpacity 0.5 by default.
        property int processInterval: 165

        function drawRadialGradient() {
            brushTool.currentPoint = brushTool.savePoint()
            var gradient = tempCanvas.ctx.createRadialGradient(brushTool.currentPoint.x, brushTool.currentPoint.y, 1, brushTool.currentPoint.x,                                                                       brushTool.currentPoint.y, brushTool.radiusSize)
            gradient.addColorStop(0, items.colorStop1)
            gradient.addColorStop(1, items.colorStop2)
            tempCanvas.ctx.fillStyle = gradient;
            tempCanvas.ctx.fillRect(brushTool.currentPoint.x - brushTool.radiusSize, brushTool.currentPoint.y - brushTool.radiusSize, brushTool.toolSize, brushTool.toolSize)
            tempCanvas.requestPaint()
        }

        function modeInit() {
            brushTool.toolSize = 300 / items.devicePixelRatio  // TODO: Hardcoded for now...
            tempCanvas.ctx.lineWidth = brushTool.toolSize
            brushTool.defaultModeInit()
            processTimer.interval = processInterval
            items.colorStop1 = items.foregroundColor
            items.colorStop1.a = 0.1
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
        // note: toolSize range between 1 and 10
        property var connectedPoints: []
        property int distance: 1000 * brushTool.toolSize

        function modeInit() {
            brushTool.toolSize = 2 / items.devicePixelRatio  // TODO: Hardcoded for now...
            tempCanvas.ctx.lineWidth = brushTool.toolSize
            brushTool.defaultModeInit()
            connectedPoints = []
        }

        function start() {
            brushTool.defaultModeStart()
            tempCanvas.ctx.globalAlpha = brushTool.toolOpacity
            connectedPoints.push(brushTool.currentPoint)
            processTimer.restart()
        }

        function process() {
            connectedPoints.push(brushTool.savePoint())

            var p1 = connectedPoints[0]
            var p2 = connectedPoints[1]

            if(!p1 || !p2) {
                return
            }

            tempCanvas.ctx.beginPath()
            tempCanvas.ctx.moveTo(p1.x, p1.y)

            for(var i = 1, len = connectedPoints.length; i < len; i++) {
                var midPoint = brushTool.midPointBtw(p1, p2)
                tempCanvas.ctx.quadraticCurveTo(p1.x, p1.y, midPoint.x, midPoint.y)
                p1 = connectedPoints[i]
                p2 = connectedPoints[i+1]
            }
            tempCanvas.ctx.lineTo(p1.x, p1.y)
            tempCanvas.ctx.stroke()

            for(var i = 0; i < connectedPoints.length; i++) {
                var dx = connectedPoints[i].x - connectedPoints[connectedPoints.length-1].x;
                var dy = connectedPoints[i].y - connectedPoints[connectedPoints.length-1].y;
                var d = dx * dx + dy * dy;

                if(d < distance) {
                    tempCanvas.ctx.beginPath();
                    tempCanvas.ctx.moveTo(connectedPoints[connectedPoints.length-1].x + (dx * 0.1),
                                            connectedPoints[connectedPoints.length-1].y + (dy * 0.1));
                    tempCanvas.ctx.lineTo(connectedPoints[i].x - (dx * 0.1),
                                            connectedPoints[i].y - (dy * 0.1));
                    tempCanvas.ctx.stroke();
                }
            }
            tempCanvas.requestPaint()
        }

        function stop() {
            connectedPoints = []
            brushTool.defaultModeStop()
        }
    }

    Item {
        id: sprayBrush
        // note: toolSize range between 10 and 150 (actual radius is * 2...)
        property int processInterval: 66
        property int numberOfParticles: (brushTool.toolSize * brushTool.toolSize) / 100
        property bool circlesMode: false
        property int circlesSize: 5
        property real circlesRadius: circlesSize * 0.5
        property real pixelSize: 1 / items.devicePixelRatio
        property real toolSizeSquare: Math.pow(brushTool.toolSize, 2)

        function sprayPixels() {
            brushTool.currentPoint = brushTool.savePoint()
            for(var i = numberOfParticles; i--; i > 0) {
                var radius = brushTool.toolSize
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
                var radius = brushTool.toolSize
                var offsetX = brushTool.getRandomInt(-radius, radius);
                var offsetY = brushTool.getRandomInt(-radius, radius);
                if(Math.pow(offsetX, 2) + Math.pow(offsetY, 2) <= toolSizeSquare) {
                    tempCanvas.ctx.roundedRect(brushTool.currentPoint.x + offsetX, brushTool.currentPoint.y + offsetY, circlesSize, circlesSize, circlesRadius, circlesRadius);
                }
            }
            tempCanvas.ctx.fill()
            tempCanvas.requestPaint()
        }

        function modeInit() {
            brushTool.toolSize = 150 / items.devicePixelRatio  // TODO: Hardcoded for now...
            tempCanvas.ctx.lineWidth = brushTool.toolSize
            brushTool.defaultModeInit()
            processTimer.interval = processInterval
        }

        function start() {
            if(circlesMode){
                sprayCircles()
            } else {
                sprayPixels()
            }
            processTimer.restart()
        }

        function process() {
            if(circlesMode){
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
        property int processInterval: 33
        function drawCircle() {
            brushTool.currentPoint = brushTool.savePoint()
            tempCanvas.ctx.beginPath()
            tempCanvas.ctx.arc(brushTool.currentPoint.x, brushTool.currentPoint.y, brushTool.radiusSize, 0, brushTool.fullCircle)
            tempCanvas.ctx.fill()
            tempCanvas.ctx.stroke()
            tempCanvas.requestPaint()
        }

        function modeInit() {
            brushTool.toolSize = 50 / items.devicePixelRatio  // TODO: Hardcoded for now...
            tempCanvas.ctx.lineWidth = 1.5 / items.devicePixelRatio
            processTimer.interval = processInterval
            tempCanvas.ctx.globalCompositeOperation = "source-over"
            tempCanvas.ctx.lineCap = tempCanvas.ctx.lineJoin = "round"
            tempCanvas.ctx.strokeStyle = Qt.rgba(1,1,1,1)
            tempCanvas.ctx.fillStyle = items.foregroundColor
            tempCanvas.ctx.globalAlpha = brushTool.toolOpacity

        }

        function start() {
            drawCircle()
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
