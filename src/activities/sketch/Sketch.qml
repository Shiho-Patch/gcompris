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
            property int buttonSize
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
        }

        function clearOpenPanels() {
            // reset saved open panel to isOpen = false, as they close automatically on window size change.
            if(items.openPanel) {
                items.openPanel.forceClose()
                items.openPanel = null
            }
        }

        onWidthChanged: {
            clearOpenPanels()
        }

        onHeightChanged: {
            clearOpenPanels()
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
        BrushTool{
            id: brushTool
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
            icon1Source: toolButtonsGrid.selectedButton.iconSource
            icon2Source: toolButtonsGrid.selectedButton.toolSettingsPanel.selectedModeButton.iconSource
            icon2Opacity: toolButtonsGrid.selectedButton.toolSettingsPanel.modeIconOpacity

            onClose: {
                toolButtonsGrid.selectedButton.toolSettingsPanel.toolModeInit()
            }

            Item {
                id: toolsArea
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: items.baseMargins
                height: toolButtonsSize

                property int toolButtonsSize: Math.min((toolButtonsGrid.width - items.baseMargins * 5) * 0.16,
                                                        60 * ApplicationInfo.ratio)

                GCText {
                    id: toolsLabel
                    text: qsTr("Tools")
                    color: items.contentColor
                    width: parent.width * 0.25
                    height: parent.height
                    fontSize: regularSize
                    fontSizeMode: Text.Fit
                    anchors.left: parent.left
                    anchors.bottom:parent.bottom
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Grid {
                    id: toolButtonsGrid
                    spacing: items.baseMargins
                    columns: 6
                    rows: 1
                    height: parent.height
                    width: parent.width * 0.75 - items.baseMargins
                    anchors.left: toolsLabel.right
                    anchors.leftMargin: items.baseMargins

                    property Item selectedButton: brushToolButton // NOTE init default value on start

                    function selectTool(buttonToSelect, toolToSelect) {
                        if(selectedButton.toolSettingsPanel) // TODO rm when all buttons have a toolSettingsPanel
                            selectedButton.toolSettingsPanel.visible = false
                        scrollSound.play()
                        selectedButton = buttonToSelect
                        items.selectedTool = null
                        items.eraserMode = selectedButton.toolSettingsPanel.eraserTool
                        items.selectedTool = toolToSelect
                        if(selectedButton.toolSettingsPanel)  // TODO rm when all buttons have a toolSettingsPanel
                            selectedButton.toolSettingsPanel.visible = true
                        selectedButton.toolSettingsPanel.setToolMode()
                        items.selectedTool.init()
                    }

                    SelectionButton {
                        id: brushToolButton
                        buttonSize: parent.height
                        isButtonSelected: toolButtonsGrid.selectedButton == self
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        property alias toolSettingsPanel: brushToolSettings
                        onButtonClicked: {
                            parent.selectTool(self, brushTool)
                        }
                    }

                    SelectionButton {
                        id: geometryToolButton
                        buttonSize: parent.height
                        isButtonSelected: toolButtonsGrid.selectedButton == self
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        onButtonClicked: {
                            // items.selectedTool = geometryTool
                            console.log("button 2 clicked")
                        }
                    }

                    SelectionButton {
                        id: gradientToolButton
                        buttonSize: parent.height
                        isButtonSelected: toolButtonsGrid.selectedButton == self
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        onButtonClicked: {
                            // items.selectedTool = gradientTool
                            console.log("button 3 clicked")
                        }
                    }

                    SelectionButton {
                        id: stampToolButton
                        buttonSize: parent.height
                        isButtonSelected: toolButtonsGrid.selectedButton == self
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        onButtonClicked: {
                            // items.selectedTool = stampTool
                            console.log("button 4 clicked")
                        }
                    }

                    SelectionButton {
                        id: textToolButton
                        buttonSize: parent.height
                        isButtonSelected: toolButtonsGrid.selectedButton == self
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        onButtonClicked: {
                            // items.selectedTool = textTool
                            console.log("button 5 clicked")
                        }
                    }

                    SelectionButton {
                        id: eraserToolButton
                        buttonSize: parent.height
                        isButtonSelected: toolButtonsGrid.selectedButton == self
                        iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                        property alias toolSettingsPanel: eraserToolSettings
                        onButtonClicked: {
                            parent.selectTool(self, brushTool)
                        }
                    }
                }
            }

            Rectangle {
                id: toolPanelVerticalSpacer
                color: items.contentColor
                opacity: 0.5
                height: ApplicationInfo.ratio
                anchors.top: toolsArea.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: items.baseMargins
            }

            BrushToolSettings {
                id: brushToolSettings
                visible: true // NOTE init default value on start
                anchors.top: toolPanelVerticalSpacer.bottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: items.baseMargins
            }

            BrushToolSettings {
                id: eraserToolSettings
                eraserTool: true
                anchors.top: toolPanelVerticalSpacer.bottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: items.baseMargins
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
                    height: items.buttonSize
                    width: items.buttonSize
                    sourceSize.width: items.buttonSize
                    sourceSize.height: items.buttonSize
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
                    height: items.buttonSize
                    width: items.buttonSize
                    sourceSize.width: items.buttonSize
                    sourceSize.height: items.buttonSize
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
                    items.buttonSize: Math.min(((background.height - bar.height * 1.2) - 15 * items.baseMargins) * 0.125, 50 * ApplicationInfo.ratio)
                    items.panelHandleWidth: items.buttonSize + items.baseMargins * 3
                    items.panelHandleHeight: items.buttonSize * 2 + items.baseMargins * 3
                    items.panelHandleColumns: 1
                    items.panelHandleRows: 2
                    items.panelGridY: items.baseMargins

                    layoutArea.anchors.topMargin: items.baseMargins
                    layoutArea.anchors.rightMargin: items.buttonSize + items.baseMargins * 3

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
                    items.buttonSize: Math.min((background.width - 15 * items.baseMargins) * 0.125, 50 * ApplicationInfo.ratio)
                    items.panelHandleWidth: items.buttonSize * 2 + items.baseMargins * 3
                    items.panelHandleHeight: items.buttonSize + items.baseMargins * 3
                    items.panelHandleColumns: 2
                    items.panelHandleRows: 1
                    items.panelGridY: items.baseMargins * 2

                    layoutArea.anchors.topMargin: items.buttonSize + items.baseMargins * 3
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
