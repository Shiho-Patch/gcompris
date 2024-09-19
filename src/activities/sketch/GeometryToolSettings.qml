/* GCompris - GeometryToolSettings.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import GCompris 1.0
import "../../core"

Item {
    id: geometryToolSettings
    visible: false

    // used to define if it's the brushToolSettings for the eraser tool
    property bool eraserTool: false

    property Item selectedModeButton: rectangleModeButton // NOTE init default value on start
    property alias modeIconOpacity: opacitySlider.value

    function loadOpacitySettings() {
        opacitySlider.value = geometryTool.selectedMode.toolOpacity
    }

    function setOpacitySettings() {
        geometryTool.selectedMode.toolOpacity = opacitySlider.value
    }

    function loadRadiusSettings() {
        if(geometryTool.selectedMode.defaultRadius == null) {
            radiusSlider.visible = false
        } else {
            radiusSlider.visible = true
            radiusSlider.value = geometryTool.selectedMode.radius
        }
    }

    function setRadiusSettings() {
        geometryTool.selectedMode.radius = radiusSlider.value
    }

    function loadRotationSettings() {
        if(geometryTool.selectedMode.defaultToolRotation == null) {
            rotationSlider.visible = false
        } else {
            rotationSlider.visible = true
            rotationSlider.value = geometryTool.selectedMode.toolRotation
        }
    }

    function setRotationSettings() {
        geometryTool.selectedMode.toolRotation = rotationSlider.value
    }

    function loadLineWidthSettings() {
        if(geometryTool.selectedMode.defaultLineWidth == null) {
            lineWidthSlider.visible = false
        } else {
            lineWidthSlider.visible = true
            lineWidthSlider.value = geometryTool.selectedMode.lineWidth
        }
    }

    function setLineWidthSettings() {
        geometryTool.selectedMode.lineWidth = lineWidthSlider.value
    }

    function loadModeSettings() {
        loadOpacitySettings()
        loadRadiusSettings()
        loadRotationSettings()
        loadLineWidthSettings()
    }

    // Set selected mode on geometry tool
    function setToolMode() {
        geometryTool.selectedMode = selectedModeButton.geometryMode
        loadModeSettings()
    }

    // Save selected mode for current tool, then call setToolMode
    function selectMode(modeButton) {
        selectedModeButton = modeButton
        setToolMode()
    }

    // Reload default values for selected tool mode
    function reloadDefaultModeSettings() {
        geometryTool.selectedMode.toolOpacity = geometryTool.selectedMode.defaultToolOpacity
        if(geometryTool.selectedMode.defaultRadius != null) {
            geometryTool.selectedMode.toolRadius = geometryTool.selectedMode.defaultToolRadius
        }
        if(geometryTool.selectedMode.defaultToolRotation != null) {
            geometryTool.selectedMode.toolRotation = geometryTool.selectedMode.defaultToolRotation
        }
        if(geometryTool.selectedMode.defaultLineWidth != null) {
            geometryTool.selectedMode.lineWidth = geometryTool.selectedMode.defaultLineWidth
        }

        // then load again the settings to the panel
        loadModeSettings()
    }

    GCText {
        id: toolTitle
        text: qsTr("Geometry Tools")
        color: items.contentColor
        width: geometryModeListArea.width
        height: parent.height * 0.1
        fontSize: regularSize
        fontSizeMode: Text.Fit
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
    }

    Item {
        id: geometryModeListArea
        width: parent.width * 0.3
        anchors.top: toolTitle.bottom
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: resetMode.buttonSize + items.baseMargins

        property int buttonSize: Math.min((width - items.baseMargins) * 0.5,
                                          (height - items.baseMargins * 2) * 0.33)
        Grid {
            id: geometryModeList
            anchors.centerIn: parent
            columns: 2
            rows: 3
            spacing: items.baseMargins

            SelectionButton {
                // rectangle mode
                id: rectangleModeButton
                buttonSize: geometryModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/rectangleTool.svg"
                property Item geometryMode: geometryTool.rectangleMode
                onButtonClicked: {
                    geometryToolSettings.selectMode(self)
                }
            }
            SelectionButton {
                // square mode
                id: squareModeButton
                buttonSize: geometryModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/squareTool.svg"
                property Item geometryMode: geometryTool.squareMode
                onButtonClicked: {
                    geometryToolSettings.selectMode(self)
                }
            }
            SelectionButton {
                // oval mode
                id: ovalModeButton
                buttonSize: geometryModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/ovalTool.svg"
                property Item geometryMode: geometryTool.ovalMode
                onButtonClicked: {
                    geometryToolSettings.selectMode(self)
                }
            }
            SelectionButton {
                // circle mode
                id: circleModeButton
                buttonSize: geometryModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/circleTool.svg"
                property Item geometryMode: geometryTool.circleMode
                onButtonClicked: {
                    geometryToolSettings.selectMode(self)
                }
            }
            SelectionButton {
                // freeLineMode mode
                id: freeLineModeButton
                buttonSize: geometryModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/freeLineTool.svg"
                property Item geometryMode: geometryTool.freeLineMode
                onButtonClicked: {
                    geometryToolSettings.selectMode(self)
                }
            }
            SelectionButton {
                // hortoLine mode
                id: hortoLineModeButton
                buttonSize: geometryModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/hortoLineTool.svg"
                property Item geometryMode: geometryTool.hortoLineMode
                onButtonClicked: {
                    geometryToolSettings.selectMode(self)
                }
            }
        }

    }

    Item {
        anchors.top: geometryModeListArea.bottom
        anchors.topMargin: items.baseMargins
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: geometryModeListArea.width

        ActionButton {
            id: resetMode
            buttonSize: 50 * ApplicationInfo.ratio
            iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
            anchors.centerIn: parent

            onButtonClicked: {
                geometryToolSettings.reloadDefaultModeSettings()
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
        anchors.left: geometryModeListArea.right
        anchors.leftMargin: items.baseMargins
    }

    Item {
        id: geometryModeSettingsArea
        height: parent.height
        anchors.top: parent.top
        anchors.left: horizontalSpacer.right
        anchors.leftMargin: items.baseMargins
        anchors.right: parent.right

        property real controlsHeight: height * 0.1

        Column {
            anchors.fill: parent
            spacing: items.baseMargins

            SliderSettings {
                id: lineWidthSlider
                width: geometryModeSettingsArea.width
                height: geometryModeSettingsArea.controlsHeight * 2
                controlsHeight: geometryModeSettingsArea.controlsHeight
                labelText: qsTr("Line Width")
                from: 1
                to: 50
                stepSize: 1
                value: 0
                onSliderMoved: {
                    geometryToolSettings.setLineWidthSettings()
                }
            }

            SliderSettings {
                id: rotationSlider
                width: geometryModeSettingsArea.width
                height: geometryModeSettingsArea.controlsHeight * 2
                controlsHeight: geometryModeSettingsArea.controlsHeight
                labelText: qsTr("Rotation")
                from: 0
                to: 90
                stepSize: 5
                value: 0
                onSliderMoved: {
                    geometryToolSettings.setRotationSettings()
                }
            }

            SliderSettings {
                id: radiusSlider
                width: geometryModeSettingsArea.width
                height: geometryModeSettingsArea.controlsHeight * 2
                controlsHeight: geometryModeSettingsArea.controlsHeight
                labelText: qsTr("Rounded Corners")
                from: 0
                to: 100
                stepSize: 1
                value: 0
                onSliderMoved: {
                    geometryToolSettings.setRadiusSettings()
                }
            }

            SliderSettings {
                id: opacitySlider
                width: geometryModeSettingsArea.width
                height: geometryModeSettingsArea.controlsHeight * 2
                controlsHeight: geometryModeSettingsArea.controlsHeight
                labelText: qsTr("Opacity")
                from: 0.1
                to: 1
                stepSize: 0.1
                value: 0.5
                source: selectedModeButton.iconSource ? selectedModeButton.iconSource : ""
                useImageInfo: true
                onSliderMoved: {
                    geometryToolSettings.setOpacitySettings()
                }
            }
        }
    }
}
