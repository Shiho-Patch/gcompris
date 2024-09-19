/* GCompris - GradientToolSettings.qml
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

    property Item selectedModeButton: linearModeButton // NOTE init default value on start
    property alias modeIconOpacity: opacitySlider.value

    function loadOpacitySettings() {
        opacitySlider.value = geometryTool.selectedMode.toolOpacity
    }

    function setOpacitySettings() {
        gradientTool.selectedMode.toolOpacity = opacitySlider.value
    }

    function loadRadiusSettings() {
        if(gradientTool.selectedMode.defaultCenterRadius == null) {
            radiusSlider.visible = false
        } else {
            radiusSlider.visible = true
            radiusSlider.value = gradientTool.selectedMode.centerRadius
        }
    }

    function setRadiusSettings() {
        gradientTool.selectedMode.centerRadius = radiusSlider.value
    }

    function loadModeSettings() {
        loadOpacitySettings()
        loadRadiusSettings()
    }

    // Set selected mode on gradient tool
    function setToolMode() {
        gradientTool.selectedMode = selectedModeButton.gradientMode
        loadModeSettings()
    }

    // Save selected mode for current tool, then call setToolMode
    function selectMode(modeButton) {
        selectedModeButton = modeButton
        setToolMode()
    }

    // Reload default values for selected tool mode
    function reloadDefaultModeSettings() {
        gradientTool.selectedMode.toolOpacity = gradientTool.selectedMode.defaultToolOpacity
        if(gradientTool.selectedMode.defaultCenterRadius != null) {
            gradientTool.selectedMode.centerRadius = gradientTool.selectedMode.defaultCenterRadius
        }

        // then load again the settings to the panel
        loadModeSettings()
    }

    GCText {
        id: toolTitle
        text: qsTr("Gradient Tools")
        color: items.contentColor
        width: gradientModeListArea.width
        height: parent.height * 0.1
        fontSize: regularSize
        fontSizeMode: Text.Fit
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
    }

    Item {
        id: gradientModeListArea
        width: parent.width * 0.3
        anchors.top: toolTitle.bottom
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: resetMode.buttonSize + items.baseMargins

        property int buttonSize: Math.min((width - items.baseMargins) * 0.5,
                                          (height - items.baseMargins * 2) * 0.33)
        Grid {
            id: gradientModeList
            anchors.centerIn: parent
            columns: 2
            rows: 3
            spacing: items.baseMargins

            SelectionButton {
                // linear mode
                id: linearModeButton
                buttonSize: gradientModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/linearGradient.svg"
                property Item gradientMode: gradientTool.linearGradient
                onButtonClicked: {
                    gradientToolSettings.selectMode(self)
                }
            }
            SelectionButton {
                // radial mode
                id: radialModeButton
                buttonSize: gradientModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/radialGradient.svg"
                property Item gradientMode: gradientTool.radialGradient
                onButtonClicked: {
                    gradientToolSettings.selectMode(self)
                }
            }
            SelectionButton {
                // inverted radial mode
                id: invertedRadialModeButton
                buttonSize: gradientModeListArea.buttonSize
                isButtonSelected: selectedModeButton == self
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/invertedRadialGradient.svg"
                property Item gradientMode: gradientTool.invertedRadialGradient
                onButtonClicked: {
                    gradientToolSettings.selectMode(self)
                }
            }
        }
    }

    Item {
        anchors.top: gradientModeListArea.bottom
        anchors.topMargin: items.baseMargins
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: gradientModeListArea.width

        ActionButton {
            id: resetMode
            buttonSize: 50 * ApplicationInfo.ratio
            iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
            anchors.centerIn: parent

            onButtonClicked: {
                gradientToolSettings.reloadDefaultModeSettings()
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
        anchors.left: gradientModeListArea.right
        anchors.leftMargin: items.baseMargins
    }

    Item {
        id: gradientModeSettingsArea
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
                id: radiusSlider
                width: gradientModeSettingsArea.width
                height: gradientModeSettingsArea.controlsHeight * 2
                controlsHeight: gradientModeSettingsArea.controlsHeight
                labelText: qsTr("Center Radius")
                from: 1
                to: 100
                stepSize: 1
                value: 1
                onSliderMoved: {
                    gradientToolSettings.setRadiusSettings()
                }
            }

            SliderSettings {
                id: opacitySlider
                width: gradientModeSettingsArea.width
                height: gradientModeSettingsArea.controlsHeight * 2
                controlsHeight: gradientModeSettingsArea.controlsHeight
                labelText: qsTr("Opacity")
                from: 0.1
                to: 1
                stepSize: 0.1
                value: 1
                source: selectedModeButton.iconSource ? selectedModeButton.iconSource : ""
                useImageInfo: true
                onSliderMoved: {
                    gradientToolSettings.setOpacitySettings()
                }
            }
        }
    }

}
