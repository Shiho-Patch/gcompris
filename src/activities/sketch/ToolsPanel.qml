/* GCompris - ToolsPanel.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../../core"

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
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/brushTools.svg"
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
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/eraserTools.svg"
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


