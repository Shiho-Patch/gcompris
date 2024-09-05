/* GCompris - BrushToolSettings.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import GCompris 1.0
import "../../core"

Item {
    id: brushToolSettings

    visible: false

    property bool eraserMode: false
    property Item selectedModeButton: roundBrushButton // NOTE init default value on start
    property alias modeIconOpacity: opacitySlider.value

    // Load opacity settings from selected brush mode
    function loadOpacitySettings() {
        if(eraserMode)
            opacitySlider.value = brushTool.selectedMode.eraserBrushOpacity
        else
            opacitySlider.value = brushTool.selectedMode.brushOpacity
    }

    // Set opacity setting to selected brush mode
    function setOpacitySettings() {
        if(eraserMode)
            brushTool.selectedMode.eraserBrushOpacity = opacitySlider.value
        else
            brushTool.selectedMode.brushOpacity = opacitySlider.value
    }

    function loadSizSettings() {
        sizeSlider.from = brushTool.selectedMode.minBrushSize
        sizeSlider.to = brushTool.selectedMode.maxBrushSize
        sizeSlider.stepSize = brushTool.selectedMode.sizeSliderStepSize
        if(eraserMode)
            sizeSlider.value = brushTool.selectedMode.eraserBrushSize
        else
            sizeSlider.value = brushTool.selectedMode.brushSize
    }

    // Set opacity setting to selected brush mode
    function setSizeSettings() {
        if(eraserMode)
            brushTool.selectedMode.eraserBrushSiwe = sizeSlider.value
        else
            brushTool.selectedMode.brushSize = sizeSlider.value
    }

    // Load all settings from selected brush mode
    function loadModeSettings() {
        loadOpacitySettings()
        loadSizSettings()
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
        if(eraserMode) {
            brushTool.selectedMode.eraserBrushOpacity = brushTool.selectedMode.defaultEraserBrushOpacity
            brushTool.selectedMode.eraserBrushSize = brushTool.selectedMode.defaultEraserBrushSize
        } else {
            brushTool.selectedMode.brushOpacity = brushTool.selectedMode.defaultBrushOpacity
            brushTool.selectedMode.brushSize = brushTool.selectedMode.defaultBrushSize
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
            //
            // Item {
            //     id: dotsSizeSliderArea
            // }
            //
            // Item {
            //     id: densitySliderArea
            // }
            //
            // Item {
            //     id: speedSliderArea
            // }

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
