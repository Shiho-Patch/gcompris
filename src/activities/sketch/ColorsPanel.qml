/* GCompris - ColorsPanel.qml
 *
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import "../../core"

FoldablePanel {
    id: colorsPanel
    icon1Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
    icon2Source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"

    onClose: {
        items.selectedTool.selectedMode.modeInit()
    }

    function selectColor(colorToSelect) {
        items.selectedForegroundColor = colorToSelect
    }

    property var palettesList: [
        // Test Palette 1
        [Qt.rgba(0, 0, 0, 1), Qt.rgba(0.91, 0.47, 0.21, 1), Qt.rgba(0.91, 0.73, 0.21, 1),
        Qt.rgba(0.46, 0.82, 0.11, 1), Qt.rgba(0.11, 0.82, 0.82, 1), Qt.rgba(0.11, 0.55, 0.82, 1),
        Qt.rgba(0.8, 0.47, 0.84, 1), Qt.rgba(0.88, 0.44, 0.44, 1), Qt.rgba(1, 1, 1, 1)],
        // Grey Palette
        [Qt.rgba(0.1, 0.1, 0.1, 1), Qt.rgba(0.2, 0.2, 0.2, 1), Qt.rgba(0.3, 0.3, 0.3, 1),
        Qt.rgba(0.4, 0.4, 0.4, 1), Qt.rgba(0.5, 0.5, 0.5, 1), Qt.rgba(0.6, 0.6, 0.6, 1),
        Qt.rgba(0.7, 0.7, 0.7, 1), Qt.rgba(0.8, 0.8, 0.8, 1), Qt.rgba(0.9, 0.9, 0.9, 1)]
    ]

    Rectangle {
        id: handleColorDisplay
        parent: icon2
        anchors.fill: parent
        anchors.margins: ApplicationInfo.ratio
        z: -1
        radius: width * 0.5
        color: items.selectedForegroundColor
    }

    // MouseArea {
    //     anchors.fill: parent
    //     onClicked: {
    //         console.log(items.selectedForegroundColor.r)
    //         console.log(items.selectedForegroundColor.g)
    //         console.log(items.selectedForegroundColor.b)
    //         console.log(items.selectedForegroundColor.a)
    //         console.log(items.selectedForegroundColor.hsvHue) // works also with hsl Hue Saturation Lightness
    //         console.log(items.selectedForegroundColor.hsvSaturation)
    //         console.log(items.selectedForegroundColor.hsvValue)
    //     }
    // }

    Component {
        id: paletteItem
        Item {
            height: leftButton.height
            width: height

            Grid {
                rows: 3
                columns: 3
                width: parent.width - items.baseMargins * 2
                height: width
                anchors.centerIn: parent
                Rectangle {
                    id: firstRectangle
                    width: parent.width * 0.33
                    height: width
                    color: modelData[0]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[1]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[2]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[3]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[4]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[5]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[6]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[7]
                }
                Rectangle {
                    width: firstRectangle.width
                    height: firstRectangle.height
                    color: modelData[8]
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    paletteSelector.selectPalette(index)
                }
            }
        }
    }

    Component {
        id: highlight
        Rectangle {
            height: leftButton.height
            width: height
            color: "transparent"
            border.color: items.contentColor
            border.width: 2 * ApplicationInfo.ratio
            x: paletteListView.currentItem.x
            y: paletteListView.currentItem.y
        }
    }

    Item {
        id: paletteSelector
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: items.baseMargins
        height: 50 * ApplicationInfo.ratio

        function selectPreviousPalette() {
            if(paletteListView.currentIndex == 0)
                return
            selectPalette(paletteListView.currentIndex - 1)
        }

        function selectNextPalette() {
            if(paletteListView.currentIndex == paletteListView.count - 1)
                return
            selectPalette(paletteListView.currentIndex + 1)
        }

        function selectPalette(index) {
            paletteListView.currentIndex = index
            colorsPanel.selectColor(palettesList[index][0])
        }

        GCText {
            id: palettesLabel
            text: qsTr("Palettes")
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

        Row {
            anchors.left: palettesLabel.right
            anchors.right: parent.right
            spacing: items.baseMargins

            Item {
                id: leftButton
                height: paletteSelector.height
                width: height * 0.5

                Image {
                    id: leftButtonIcon
                    anchors.fill: parent
                    source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                    sourceSize.width: width
                    sourceSize.height: height
                    opacity: paletteListView.currentIndex == 0 ? 0.5 : 1
                }

                MouseArea {
                    anchors.fill: parent
                    onPressed: leftButtonIcon.scale = 0.9
                    onReleased: leftButtonIcon.scale = 1
                    enabled: leftButtonIcon.opacity == 1
                    onClicked: {
                        paletteSelector.selectPreviousPalette()
                    }
                }
            }

            ListView {
                id: paletteListView
                width: parent.width - leftButton.width - rightButton.width - items.baseMargins * 2
                height: leftButton.height
                orientation: ListView.Horizontal
                boundsBehavior: Flickable.StopAtBounds
                highlight: highlight
                highlightFollowsCurrentItem: false
                clip: true
                model: palettesList
                delegate: paletteItem
                onCurrentIndexChanged: {
                    positionViewAtIndex(currentIndex, ListView.Contain)
                }
            }

            Item {
                id: rightButton
                height: leftButton.height
                width: height * 0.5

                Image {
                    id: rightButtonIcon
                    anchors.fill: parent
                    source: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                    sourceSize.width: items.buttonSize
                    sourceSize.height: items.buttonSize
                    opacity: paletteListView.currentIndex == paletteListView.count - 1 ? 0.5 : 1
                }

                MouseArea {
                    anchors.fill: parent
                    onPressed: rightButtonIcon.scale = 0.9
                    onReleased: rightButtonIcon.scale = 1
                    enabled: rightButtonIcon.opacity == 1
                    onClicked: {
                        paletteSelector.selectNextPalette()
                    }
                }
            }
        }
    }

    Rectangle {
        id: panelVerticalSpacer
        color: items.contentColor
        opacity: 0.5
        height: ApplicationInfo.ratio
        anchors.top: paletteSelector.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: items.baseMargins
    }

    Item {
        id: colorButtonsArea
        anchors.top: panelVerticalSpacer.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: panelHorizontalSpacer.left
        anchors.margins: items.baseMargins

        GCText {
            id: colorsTitle
            text: qsTr("Colors")
            color: items.contentColor
            width: colorButtonsArea.width
            height: parent.height * 0.1
            fontSize: regularSize
            fontSizeMode: Text.Fit
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: Text.AlignHCenter
        }

        Component {
            id: colorButton

            Item {
                width: colorButtonsGridArea.colorButtonsWidth
                height: colorButtonsGridArea.colorButtonsHeight

                Rectangle {
                    width: colorButtonsGridArea.colorButtonsWidth - items.baseMargins * 2
                    height: colorButtonsGridArea.colorButtonsHeight - items.baseMargins * 2
                    radius: items.baseMargins
                    anchors.centerIn: parent
                    color: modelData
                    border.color: items.contentColor
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        colorButtonsGrid.currentIndex = index
                        colorsPanel.selectColor(modelData)
                    }
                }
            }
        }

        Component {
            id: colorButtonsHighlight
            Rectangle {
                width: colorButtonsGridArea.colorButtonsWidth
                height: colorButtonsGridArea.colorButtonsHeight
                radius: items.baseMargins
                color: "transparent"
                border.color: items.contentColor
                border.width: 2 * ApplicationInfo.ratio
                x: colorButtonsGrid.currentItem ? colorButtonsGrid.currentItem.x : 0
                y: colorButtonsGrid.currentItem ? colorButtonsGrid.currentItem.y : 0
            }
        }

        Item {
            id: colorButtonsGridArea
            width: parent.width
            anchors.top: colorsTitle.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: resetButtonArea.top
            anchors.bottomMargin: items.baseMargins

            property int colorButtonsWidth: (width - items.baseMargins * 2) * 0.33
            property int colorButtonsHeight: (height - items.baseMargins * 2) * 0.33

            GridView {
                id: colorButtonsGrid
                anchors.fill: parent
                cellWidth: colorButtonsGridArea.colorButtonsWidth
                cellHeight: colorButtonsGridArea.colorButtonsHeight
                highlight: colorButtonsHighlight
                highlightFollowsCurrentItem: false
                interactive: false
                model: palettesList[paletteListView.currentIndex]
                delegate: colorButton
            }
        }

        Item {
            id: resetButtonArea
            height: 50 * ApplicationInfo.ratio
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom

            ActionButton {
                id: resetButton
                buttonSize: 50 * ApplicationInfo.ratio
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                anchors.centerIn: parent

                onButtonClicked: {
                    // TODO
                    return
                }
            }
        }

    }

    Rectangle {
        id: panelHorizontalSpacer
        color: items.contentColor
        opacity: 0.5
        width: ApplicationInfo.ratio
        anchors.top: panelVerticalSpacer.bottom
        anchors.bottom: parent.bottom
        anchors.margins: items.baseMargins
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Item {
        id: colorControlsArea
        anchors.top: panelVerticalSpacer.bottom
        anchors.bottom: parent.bottom
        anchors.left: panelHorizontalSpacer.right
        anchors.right: parent.right
        anchors.margins: items.baseMargins
    }

}
