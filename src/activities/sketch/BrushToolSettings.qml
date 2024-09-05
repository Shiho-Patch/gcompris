/* GCompris - BrushToolSettings.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import GCompris 1.0

Item {
    id: brushToolSettings

    visible: false

    // used to define if it's the brushToolSettings for the eraser tool
    property bool eraserTool: false

    property Item selectedModeButton: roundBrushButton // NOTE init default value on start
    property alias modeIconOpacity: opacitySlider.value

    // Load opacity settings from selected brush mode
    function loadOpacitySettings() {
        if(eraserTool)
            opacitySlider.value = brushTool.selectedMode.eraserBrushOpacity
        else
            opacitySlider.value = brushTool.selectedMode.brushOpacity
    }

    // Set opacity setting to selected brush mode
    function setOpacitySettings() {
        if(eraserTool)
            brushTool.selectedMode.eraserBrushOpacity = opacitySlider.value
        else
            brushTool.selectedMode.brushOpacity = opacitySlider.value
    }

    // Load size settings from selected brush mode
    function loadSizeSettings() {
        sizeSlider.from = brushTool.selectedMode.minBrushSize
        sizeSlider.to = brushTool.selectedMode.maxBrushSize
        sizeSlider.stepSize = brushTool.selectedMode.sizeSliderStepSize
        if(eraserTool)
            sizeSlider.value = brushTool.selectedMode.eraserBrushSize
        else
            sizeSlider.value = brushTool.selectedMode.brushSize
    }

    // Set size setting to selected brush mode
    function setSizeSettings() {
        if(eraserTool)
            brushTool.selectedMode.eraserBrushSize = sizeSlider.value
        else
            brushTool.selectedMode.brushSize = sizeSlider.value
    }

    // Load speed settings from selected brush mode
    function loadSpeedSettings() {
        if(!brushTool.selectedMode.speed) {
            speedSlider.visible = false
        } else {
            speedSlider.visible = true
            if(eraserTool)
                speedSlider.value = brushTool.selectedMode.eraserSpeed
            else
                speedSlider.value = brushTool.selectedMode.speed
        }
    }

    // Set speed setting to selected brush mode
    function setSpeedSettings() {
        if(!brushTool.selectedMode.speed)
            return
        if(eraserTool)
            brushTool.selectedMode.eraserSpeed = speedSlider.value
        else
            brushTool.selectedMode.speed = speedSlider.value
    }

    // Load dotsSize settings from selected brush mode
    function loadDotsSizeSettings() {
        if(!brushTool.selectedMode.dotsSize) {
            dotsSizeSlider.visible = false
        } else {
            dotsSizeSlider.visible = true
            if(eraserTool)
                dotsSizeSlider.value = brushTool.selectedMode.eraserDotsSize
            else
                dotsSizeSlider.value = brushTool.selectedMode.dotsSize
        }
    }

    // Set dotsSize setting to selected brush mode
    function setDotsSizeSettings() {
        if(!brushTool.selectedMode.dotsSize)
            return
        if(eraserTool)
            brushTool.selectedMode.eraserDotsSize = dotsSizeSlider.value
        else
            brushTool.selectedMode.dotsSize = dotsSizeSlider.value
    }

    // Load all settings from selected brush mode
    function loadModeSettings() {
        loadOpacitySettings()
        loadSizeSettings()
        loadSpeedSettings()
        loadDotsSizeSettings()
    }

    // Set selected mode on brush tool
    function setToolMode() {
        brushTool.selectedMode = selectedModeButton.brushMode
        loadModeSettings()
    }

    // Save selected mode for current tool (brush or eraser), then call setToolMode
    function selectMode(modeButton) {
        selectedModeButton = modeButton
        setToolMode()
    }

    // Reload default values for selected tool mode
    function reloadDefaultModeSettings() {
        // opacity, size
        if(eraserTool) {
            brushTool.selectedMode.eraserBrushOpacity = brushTool.selectedMode.defaultEraserBrushOpacity
            brushTool.selectedMode.eraserBrushSize = brushTool.selectedMode.defaultEraserBrushSize
            if(brushTool.selectedMode.eraserSpeed)
                brushTool.selectedMode.eraserSpeed = brushTool.selectedMode.defaultEraserSpeed
            if(brushTool.selectedMode.eraserDotsSize)
                brushTool.selectedMode.eraserDotsSize = brushTool.selectedMode.defaultEraserDotsSize
        } else {
            brushTool.selectedMode.brushOpacity = brushTool.selectedMode.defaultBrushOpacity
            brushTool.selectedMode.brushSize = brushTool.selectedMode.defaultBrushSize
            if(brushTool.selectedMode.speed)
                brushTool.selectedMode.speed = brushTool.selectedMode.defaultSpeed
            if(brushTool.selectedMode.dotsSize)
                brushTool.selectedMode.dotsSize = brushTool.selectedMode.defaultDotsSize
        }

        // then load again the settings to the panel
        loadModeSettings()
    }

    // Init selected tool with new settings (called on tool panel closed)
    function toolModeInit() {
        brushTool.selectedMode.modeInit()
    }

    Item {
        id: brushModeListArea
        width: parent.width * 0.3
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: resetBrushMode.buttonSize + items.baseMargins

        property int buttonSize: Math.min((width - items.baseMargins) * 0.5,
                                          (height - items.baseMargins * 2) * 0.33)

        Grid {
            id: brushModeList
            anchors.centerIn: parent
            columns: 2
            rows: 3
            spacing: items.baseMargins

            SelectionButton {
                // roundBrush
                id: roundBrushButton
                buttonSize: brushModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                property Item brushMode: brushTool.roundBrush
                onButtonClicked: {
                    brushToolSettings.selectMode(self)
                }
            }

            SelectionButton {
                // fillBrush
                id: fillBrushButton
                buttonSize: brushModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                property Item brushMode: brushTool.fillBrush
                onButtonClicked: {
                    brushToolSettings.selectMode(self)
                }
            }

            SelectionButton {
                // airBrush
                id: airBrushButton
                buttonSize: brushModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                property Item brushMode: brushTool.airBrush
                onButtonClicked: {
                    brushToolSettings.selectMode(self)
                }
            }

            SelectionButton {
                // sketchBrush
                id: sketchBrushButton
                buttonSize: brushModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                property Item brushMode: brushTool.sketchBrush
                onButtonClicked: {
                    brushToolSettings.selectMode(self)
                }
            }

            SelectionButton {
                // sprayBrush
                id: sprayBrushButton
                buttonSize: brushModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                property Item brushMode: brushTool.sprayBrush
                onButtonClicked: {
                    brushToolSettings.selectMode(self)
                }
            }

            SelectionButton {
                id: circlesBrushButton
                buttonSize: brushModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                property Item brushMode: brushTool.circlesBrush
                onButtonClicked: {
                    brushToolSettings.selectMode(self)
                }
            }
        }
    }

    Item {
        anchors.top: brushModeListArea.bottom
        anchors.topMargin: items.baseMargins
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: brushModeListArea.width

        ActionButton {
            id: resetBrushMode
            buttonSize: Math.floor(50 * ApplicationInfo.ratio)
            iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
            anchors.centerIn: parent

            onButtonClicked: {
                brushToolSettings.reloadDefaultModeSettings()
            }
        }
    }

    Rectangle {
        id: horizontalSpacer
        color: items.contentColor
        opacity: 0.5
        width: ApplicationInfo.ratio
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: brushModeListArea.right
        anchors.leftMargin: items.baseMargins
    }

    Item {
        id: brushModeSettingsArea
        height: parent.height
        anchors.top: parent.top
        anchors.left: horizontalSpacer.right
        anchors.leftMargin: items.baseMargins
        anchors.right: parent.right

        property real controlsHeight: height * 0.1

        Column {
            anchors.fill: parent
            spacing: items.baseMargins

            // Item {
            //     id: patternSelectorArea
            // }

            SliderSettings {
                id: dotsSizeSlider
                visible: false // NOTE init default values on start (roundBrush doesn't have dotsSize setting)
                width: brushModeSettingsArea.width
                height: brushModeSettingsArea.controlsHeight * 2
                controlsHeight: brushModeSettingsArea.controlsHeight
                labelText: qsTr("Dots size")
                from: 1
                to: 10
                stepSize: 1
                value: 2
                onSliderMoved: {
                    brushToolSettings.setDotsSizeSettings()
                }
            }

            SliderSettings {
                id: speedSlider
                visible: false // NOTE init default values on start (roundBrush doesn't have speed setting)
                width: brushModeSettingsArea.width
                height: brushModeSettingsArea.controlsHeight * 2
                controlsHeight: brushModeSettingsArea.controlsHeight
                labelText: qsTr("Speed")
                from: 1
                to: 10
                stepSize: 1
                value: 6
                onSliderMoved: {
                    brushToolSettings.setSpeedSettings()
                }
            }

            SliderSettings {
                id: sizeSlider
                width: brushModeSettingsArea.width
                height: brushModeSettingsArea.controlsHeight * 2
                controlsHeight: brushModeSettingsArea.controlsHeight
                labelText: qsTr("Size")
                from: 1 // NOTE init default values on start (from, to, stepSize, value)
                to: 100
                stepSize: 1
                value: 5
                onSliderMoved: {
                    brushToolSettings.setSizeSettings()
                }
            }

            SliderSettings {
                id: opacitySlider
                width: brushModeSettingsArea.width
                height: brushModeSettingsArea.controlsHeight * 2
                controlsHeight: brushModeSettingsArea.controlsHeight
                labelText: qsTr("Opacity")
                from: 0.1
                to: 1
                stepSize: 0.1
                value: 0.5 // NOTE init default values on start (value; others are fixed anyway)
                source: selectedModeButton.iconSource ? selectedModeButton.iconSource : ""
                useImageInfo: true
                onSliderMoved: {
                    brushToolSettings.setOpacitySettings()
                }
            }
        }
    }
}
