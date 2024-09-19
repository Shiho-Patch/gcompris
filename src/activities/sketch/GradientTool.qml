/* GCompris - GradientTool.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick

Item {
    id: gradientTool
    property Item selectedMode: linearGradient // NOTE init default value on start
    property bool usePositionChanged: true

    property alias linearGradient: linearGradient
    property alias radialGradient: radialGradient
    property alias invertedRadialGradient: invertedRadialGradient

    onSelectedModeChanged: {
        if(tempCanvas.ctx)
            selectedMode.modeInit()
    }

    function drawLinearGradient() {
        var gradient = tempCanvas.ctx.createLinearGradient(canvasInput.lastPoint.x, canvasInput.lastPoint.y, canvasInput.currentPoint.x, canvasInput.currentPoint.y)
        gradient.addColorStop(0, items.colorStop1)
        gradient.addColorStop(1, items.colorStop2)
        tempCanvas.ctx.fillStyle = gradient;
        tempCanvas.ctx.fillRect(0, 0, tempCanvas.width, tempCanvas.height)
    }

    function drawRadialGradient() {
        var outsideRadius = Math.sqrt(Math.pow(canvasInput.currentPoint.x - canvasInput.lastPoint.x, 2) + Math.pow(canvasInput.currentPoint.y - canvasInput.lastPoint.y, 2))
        var gradient = tempCanvas.ctx.createRadialGradient(canvasInput.lastPoint.x, canvasInput.lastPoint.y, selectedMode.centerRadius, canvasInput.lastPoint.x, canvasInput.lastPoint.y, outsideRadius)
        if(selectedMode.isInverted) {
            gradient.addColorStop(0, items.colorStop2)
            gradient.addColorStop(1, items.colorStop1)
        } else {
            gradient.addColorStop(0, items.colorStop1)
            gradient.addColorStop(1, items.colorStop2)
        }
        tempCanvas.ctx.fillStyle = gradient;
        tempCanvas.ctx.fillRect(0, 0, tempCanvas.width, tempCanvas.height)
    }

    function defaultModeInit() {
        tempCanvas.opacity = selectedMode.defaultToolOpacity
        tempCanvas.ctx.lineCap = tempCanvas.ctx.lineJoin = "round"
        tempCanvas.ctx.strokeStyle = Qt.rgba(0.5,0.5,0.5,0.5)
        tempCanvas.ctx.lineWidth = 2 / items.devicePixelRatio
        tempCanvas.ctx.globalAlpha = 1
        items.colorStop1 = items.foregroundColor
        items.colorStop2 = items.foregroundColor
        items.colorStop2.a = 0
    }

    function defaultModeStart() {
        canvasInput.lastPoint = canvasInput.savePoint()
    }

    function defaultModeProcess() {
        var newPoint = canvasInput.savePoint()
        if(canvasInput.currentPoint.x == newPoint.x && canvasInput.currentPoint.y == newPoint.y) {
            return
        }
        canvasInput.currentPoint = newPoint
        tempCanvas.ctx.clearRect(0, 0, tempCanvas.width, tempCanvas.height)
        if(selectedMode.isLinear) {
            drawLinearGradient()
        } else {
            drawRadialGradient()
        }
        tempCanvas.ctx.beginPath()
        tempCanvas.ctx.moveTo(canvasInput.lastPoint.x, canvasInput.lastPoint.y)
        tempCanvas.ctx.lineTo(canvasInput.currentPoint.x, canvasInput.currentPoint.y)
        tempCanvas.ctx.stroke()
        tempCanvas.requestPaint()
    }

    function defaultModeStop() {
        tempCanvas.ctx.clearRect(0, 0, tempCanvas.width, tempCanvas.height)
        if(selectedMode.isLinear) {
            drawLinearGradient()
        } else {
            drawRadialGradient()
        }
        tempCanvas.requestPaint()
        canvasInput.resetPoints()
        tempCanvas.paintActionFinished()
    }

    Item {
        id: linearGradient
        property real toolOpacity: 1
        property real defaultToolOpacity: 1

        property bool isLinear: true

        function modeInit() {
            gradientTool.defaultModeInit()
        }

        function start() {
            gradientTool.defaultModeStart()
        }

        function process() {
            gradientTool.defaultModeProcess()
        }

        function stop() {
            gradientTool.defaultModeStop()
        }

    }

    Item {
        id: radialGradient
        property real toolOpacity: 1
        property real defaultToolOpacity: 1
        property real centerRadius: 1
        property real defaultCenterRadius: 100

        function modeInit() {
            gradientTool.defaultModeInit()
        }

        function start() {
            gradientTool.defaultModeStart()
        }

        function process() {
            gradientTool.defaultModeProcess()
        }

        function stop() {
            gradientTool.defaultModeStop()
        }
    }

    Item {
        id: invertedRadialGradient
        property real toolOpacity: 1
        property real defaultToolOpacity: 1
        property real centerRadius: 1
        property real defaultCenterRadius: 100

        property bool isInverted: true

        function modeInit() {
            gradientTool.defaultModeInit()
        }

        function start() {
            gradientTool.defaultModeStart()
        }

        function process() {
            gradientTool.defaultModeProcess()
        }

        function stop() {
            gradientTool.defaultModeStop()
        }
    }

}
