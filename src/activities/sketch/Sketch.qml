/* GCompris - Sketch.qml
 *
 * SPDX-FileCopyrightText: 2016 Toncu Stefan <stefan.toncu29@gmail.com>
 * SPDX-FileCopyrightText: 2018 Amit Sagtani <asagtani06@gmail.com>
 * SPDX-FileCopyrightText: 2019-2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import GCompris 1.0

// for StandardPaths only
import QtCore

import "../../core"
import "sketch.js" as Activity
import "qrc:/gcompris/src/core/core.js" as Core

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Rectangle {
        id: background
        anchors.fill: parent
        color: "#cacaca"
        signal start
        signal stop

        Component.onCompleted: {
            activity.start.connect(start)
            activity.stop.connect(stop)
        }

        // Add here the QML items you need to access in javascript
        QtObject {
            id: items
            property Item selectedTool: brushTool
            property Item openPanel

            property int baseMargins: 5 * ApplicationInfo.ratio
            property bool isHorizontalLayout: background.width >= background.height
            property int buttonsSize
            property real panelHandleWidth
            property real panelHandleHeight
            property int panelHandleColumns
            property int panelHandleRows
            property real panelGridY

            property bool canvasLocked: true
            property color selectedForegroundColor: Qt.rgba(0,0,0,1)
            property color foregroundColor: eraserMode ? backgroundColor : selectedForegroundColor
            property color backgroundColor: Qt.rgba(1,1,1,1)
            property color colorStop1: Qt.rgba(0,0,0,0.1)
            property color colorStop2: Qt.rgba(1,1,1,0)
            property real selectedAlpha: 0.5
            property bool eraserMode: false
            property alias layoutArea: layoutArea
            property alias canvasArea: canvasArea
            property alias canvasColor: canvasColor
            property alias canvasImage: canvasImage
            property alias tempCanvas: tempCanvas
            property alias scrollSound: scrollSound
            property alias smudgeSound: smudgeSound
            property color panelColor: "#1A1A1B"
            property color contentColor: "#D2D2D2"
            property var canvasImageSource
            property int undoIndex: 0
            // WARNING: if devicePixelRatio is not integer or .5 value (like 2.75), and software renderer is used, it will lead to incremental blur on the image...
            // Maybe we should disable the activity in case of such system combination...
            property real devicePixelRatio: Screen.devicePixelRatio
            property real grabWidth: canvasArea.width * devicePixelRatio
            property real grabHeight: canvasArea.height * devicePixelRatio

            onIsHorizontalLayoutChanged: {
                // reset all panels to isOpen = false
                if(openPanel) {
                    openPanel.isOpen = false
                    openPanel = null
                }
            }
        }

        onStart: { Activity.start(items) }
        onStop: {
            processTimer.stop()
            Activity.stop()
        }

        // TO TEST Blending modes...
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Right) {
                selectNextBlendingMode()
            }
        }
        property var blendingModes: ["source-atop", "source-in", "source-out", "source-over", "destination-atop", "destination-in", "destination-out", "destination-over", "lighter", "copy", "xor", "qt-clear", "qt-destination", "qt-multiply", "qt-screen", "qt-overlay", "qt-darken", "qt-lighten", "qt-color-dodge", "qt-color-burn", "qt-hard-light", "qt-soft-light", "qt-difference", "qt-exclusion"]
        property var selectedBlendingMode: 0
        function selectNextBlendingMode() {
            selectedBlendingMode += 1
            if(selectedBlendingMode >= blendingModes.length) {
                selectedBlendingMode = 0;
            }
            console.log("Blending mode is " + blendingModes[selectedBlendingMode])
        }
        ////

        GCSoundEffect {
            id: scrollSound
            source: "qrc:/gcompris/src/core/resource/sounds/scroll.wav"
        }

        GCSoundEffect {
            id: smudgeSound
            source: "qrc:/gcompris/src/core/resource/sounds/smudge.wav"
        }

        Item {
            id: layoutArea
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.bottomMargin: bar.height * 1.2 + items.baseMargins
            anchors.leftMargin: items.baseMargins
        }

        Item {
            id: canvasArea
            anchors.centerIn: layoutArea

            property url savePath: "file://" + ApplicationSettings.userDataPath + "/sketch/cache" + items.undoIndex.toString() + ".png"

            Rectangle {
                id: canvasColor
                anchors.fill: parent
            }

            // The QML Canvas has lots of issues when deviceRatio != 1, especially it can't load images at real pixel size, only device pixel size.
            // This makes it impossible to have good undo/redo or load images with proper resolution (not looking pixelated).
            // Using an Image instead to store the painting is the only solution I found which doesn't require coding the painting tools in C++.
            Image {
                id: canvasImage
                anchors.fill: parent
                // DO NOT use Imgage.PreserveAspectFit, as it progressively adds some blur at each paint iteration when deviceRatio != 1...
                fillMode: Image.Stretch
                cache: false
                smooth: true

                // After loading canvas result to image, clear tempCanvas
                onSourceChanged: {
                    console.log("source changed")
                    tempCanvas.ctx.clearRect(0, 0, tempCanvas.width, tempCanvas.height)
                    tempCanvas.requestPaint()
                }
            }

            Canvas {
                id: tempCanvas
                anchors.fill: parent
                scale: 1
                x: 0
                y: 0
                renderStrategy: Canvas.Immediate
                renderTarget: Canvas.Image

                property var ctx
                property url tempPath: StandardPaths.writableLocation(StandardPaths.TempLocation) + "/GCSketchCache"

                function initContext() {
                    ctx = getContext("2d")
                }

                function paintActionFinished() {
                    items.canvasLocked = true
                    canvasArea.grabToImage(function(result) {
                        items.canvasImageSource = result.url;
                        canvasImage.source = items.canvasImageSource;
                        var undoPath = tempPath + items.undoIndex.toString() + ".png"
                        result.saveToFile(undoPath)
                        // push last snapshot to undo stack
                        Activity.pushToUndo(undoPath);
                        Activity.resetRedo();
                    }, Qt.size(items.grabWidth, items.grabHeight))
                    canvasInput.brushMoved = false
                    items.canvasLocked = false
                }

                // onPainted: {
                //     if(items.canvasLocked) {
                //         paintActionFinished();
                //         items.canvasLocked = false;
                //     }
                // }

                MouseArea {
                    id: canvasInput
                    anchors.fill: parent
                    enabled: true

                    property bool brushMoved: false

                    onPressed: {
                        items.selectedTool.selectedMode.start()
                    }

                    onReleased: {
                        items.selectedTool.selectedMode.stop()
                    }

                    onPositionChanged: {
                        brushMoved = true
                    }
                }

                Timer {
                    id: processTimer
                    // ~30 input per second
                    interval: 33
                    repeat: true
                    onTriggered: {
                        items.selectedTool.selectedMode.process()
                    }
                }
            }
        }

        // All tools, one Item for each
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

        MouseArea {
            anchors.fill: parent
            enabled: items.openPanel!= null
            onClicked: {
                items.openPanel.toggleOpen()
            }
        }

        FoldablePanel {
            id: menuPanel
            handleOffset: 0
            icon1Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
            icon2Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
        }

        FoldablePanel {
            id: toolsPanel
            icon1Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
            icon2Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"

            Item {
                id: toolsArea
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: items.baseMargins
                height: toolButtonsSize

                property real toolButtonsSize: Math.min(items.buttonsSize,
                                            (toolButtonsGrid.width - items.baseMargins * 5) * 0.16)

                GCText {
                    id: toolsLabel
                    text: qsTr("Tools")
                    color: items.contentColor
                    width: parent.width * 0.2
                    height: parent.height
                    fontSize: regularSize
                    fontSizeMode: Text.Fit
                    anchors.left: parent.left
                    anchors.bottom:parent.bottom
                    horizontalAlignment: Text.AlignHCenter
                }

                Grid {
                    id: toolButtonsGrid
                    spacing: items.baseMargins
                    columns: 6
                    rows: 1
                    anchors.left: toolsLabel.right
                    anchors.leftMargin: items.baseMargins
                    anchors.right: parent.right

                    property Item selectedButton: brushToolButton // TODO...

                    function selectButton(buttonToSelect, toolToSelect, eraserMode) {
                        if(selectedButton) {
                            selectedButton.isButtonSelected = false
                        }
                        scrollSound.play()
                        selectedButton = buttonToSelect
                        selectedButton.isButtonSelected = true
                        items.selectedTool = null
                        items.eraserMode = eraserMode
                        items.selectedTool = toolToSelect
                        items.selectedTool.init()
                    }

                    ToolButton {
                        id: brushToolButton
                        isButtonSelected: true // TODO...
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        function buttonClicked() {
                            parent.selectButton(brushToolButton, brushTool, false)
                        }
                    }

                    ToolButton {
                        id: geometryToolButton
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        function buttonClicked() {
                            // items.selectedTool = geometryTool
                            console.log("button 2 clicked")
                        }
                    }

                    ToolButton {
                        id: gradientToolButton
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        function buttonClicked() {
                            // items.selectedTool = gradientTool
                            console.log("button 3 clicked")
                        }
                    }

                    ToolButton {
                        id: stampToolButton
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        function buttonClicked() {
                            // items.selectedTool = stampTool
                            console.log("button 4 clicked")
                        }
                    }

                    ToolButton {
                        id: textToolButton
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        function buttonClicked() {
                            // items.selectedTool = textTool
                            console.log("button 5 clicked")
                        }
                    }

                    ToolButton {
                        id: eraserToolButton
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        function buttonClicked() {
                            parent.selectButton(eraserToolButton, brushTool, true)
                        }
                    }
                }

            }
        }

        FoldablePanel {
            id: colorPanel
            icon1Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
            icon2Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
        }

        Rectangle {
            id: undoPanel
            radius: items.baseMargins
            color: items.panelColor
            height: items.panelHandleHeight
            border.color: items.contentColor
            anchors.right: background.right
            anchors.margins: -items.baseMargins

            Grid {
                id: undoRedoGrid
                x: items.baseMargins
                y: items.panelGridY
                spacing: items.baseMargins
                columns: items.panelHandleColumns
                rows: items.panelHandleRows

                Image {
                    id: undo
                    source: "qrc:/gcompris/src/activities/sketch/resource/undo.svg"
                    height: items.buttonsSize
                    width: items.buttonsSize
                    sourceSize.width: items.buttonsSize
                    sourceSize.height: items.buttonsSize
                    MouseArea {
                        anchors.fill: parent
                        // enabled: !items.canvasLocked
                        onPressed: parent.scale = 0.9
                        onReleased: parent.scale = 1
                        onClicked: {
                            Activity.undoAction()
                        }
                    }
                }

                Image {
                    id: redo
                    source: "qrc:/gcompris/src/activities/sketch/resource/redo.svg"
                    height: items.buttonsSize
                    width: items.buttonsSize
                    sourceSize.width: items.buttonsSize
                    sourceSize.height: items.buttonsSize
                    MouseArea {
                        anchors.fill: parent
                        // enabled: !items.canvasLocked
                        onPressed: parent.scale = 0.9
                        onReleased: parent.scale = 1
                        onClicked: {
                            Activity.redoAction()
                        }
                    }
                }
            }
        }

        states: [
            State {
                name: "horizontalLayout"
                when: items.isHorizontalLayout

                PropertyChanges {
                    items.buttonsSize: Math.min(((background.height - bar.height * 1.2) - 15 * items.baseMargins) * 0.125, 50 * ApplicationInfo.ratio)
                    items.panelHandleWidth: items.buttonsSize + items.baseMargins * 3
                    items.panelHandleHeight: items.buttonsSize * 2 + items.baseMargins * 3
                    items.panelHandleColumns: 1
                    items.panelHandleRows: 2
                    items.panelGridY: items.baseMargins

                    layoutArea.anchors.topMargin: items.baseMargins
                    layoutArea.anchors.rightMargin: items.buttonsSize + items.baseMargins * 3

                    toolsPanel.handleOffset: items.panelHandleHeight + items.baseMargins
                    colorPanel.handleOffset: (items.panelHandleHeight + items.baseMargins) * 2
                    undoPanel.y: items.panelHandleHeight * 3 + items.baseMargins * 3
                    undoPanel.width: items.panelHandleWidth
                }
                AnchorChanges {
                    target: layoutArea
                    anchors.top: parent.top
                    anchors.right: parent.right
                }
            },
            State {
                name: "verticalLayout"
                when: !items.isHorizontalLayout

                PropertyChanges {
                    items.buttonsSize: Math.min((background.width - 15 * items.baseMargins) * 0.125, 50 * ApplicationInfo.ratio)
                    items.panelHandleWidth: items.buttonsSize * 2 + items.baseMargins * 3
                    items.panelHandleHeight: items.buttonsSize + items.baseMargins * 3
                    items.panelHandleColumns: 2
                    items.panelHandleRows: 1
                    items.panelGridY: items.baseMargins * 2

                    layoutArea.anchors.topMargin: items.buttonsSize + items.baseMargins * 3
                    layoutArea.anchors.rightMargin: items.baseMargins

                    toolsPanel.handleOffset: items.panelHandleWidth + items.baseMargins
                    colorPanel.handleOffset: (items.panelHandleWidth + items.baseMargins) * 2
                    undoPanel.y: -items.baseMargins
                    undoPanel.width: items.panelHandleWidth + items.baseMargins
                }
                AnchorChanges {
                    target: layoutArea
                    anchors.top: parent.top
                    anchors.right: parent.right
                }
            }

        ]

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home | reload }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onHomeClicked: {
                activity.home()
                // saveToFilePrompt.buttonPressed = "home"
                // if (!items.nothingChanged) {
                //     saveToFilePrompt.text = qsTr("Do you want to save your painting?")
                //     saveToFilePrompt.opacity = 1
                //     saveToFilePrompt.z = 200
                // } else {
                //     if (main.x == 0)
                //         load.opacity = 0
                //         activity.home()
                // }
            }
            onReloadClicked: {
                Activity.initLevel()
                // if (!items.nothingChanged) {
                //     saveToFilePrompt.buttonPressed = "reload"
                //     saveToFilePrompt.text = qsTr("Do you want to save your painting before reseting the board?")
                //     saveToFilePrompt.opacity = 1
                //     saveToFilePrompt.z = 200
                // } else {
                //     Activity.initLevel()
                // }
            }
        }
    }
}
