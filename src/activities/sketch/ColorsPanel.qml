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
        hueSelector.setValue(colorToSelect.hsvHue)
        saturationSelector.setValue(colorToSelect.hsvSaturation)
        valueSelector.setValue(colorToSelect.hsvValue)
    }

    function editSelectedColor(newColor) {
        // assign the color to items.selectedForegroundColor
        items.selectedForegroundColor = newColor
        // assign the color to the button
        colorButtonsGrid.currentItem.buttonColor = newColor
        // assign the color to the color in palette button
        paletteListView.currentItem.refreshColor(colorButtonsGrid.currentIndex, newColor)
    }

    function resetSelectedPalette() {
        // Reload all values for selected palette from defaultPaletteList
        // need to copy r/g/b values separately, as assigning Qt.rgba color directly makes a reference instead of copying value
        for(var i = 0; i < paletteList[paletteListView.currentIndex].length; i++) {
            paletteList[paletteListView.currentIndex][i].r = defaultPaletteList[paletteListView.currentIndex][i].r
            paletteList[paletteListView.currentIndex][i].g = defaultPaletteList[paletteListView.currentIndex][i].g
            paletteList[paletteListView.currentIndex][i].b = defaultPaletteList[paletteListView.currentIndex][i].b
        }
        loadPaletteToButtons(paletteListView.currentIndex)
        paletteListView.currentItem.reloadPaletteColors(paletteList[paletteListView.currentIndex])
        selectColor(colorButtonsGrid.currentItem.buttonColor)
    }

    function loadPaletteToButtons(paletteIndex) {
        // We need to manually assign again the colors as the color assignments when editing color break the bindings
        for(var i = 0; i < paletteList[paletteIndex].length; i++) {
            colorButtonsGrid.itemAtIndex(i).buttonColor = paletteList[paletteIndex][i]
        }
    }

    property var paletteList: [
        // Test Palette 1
        [Qt.rgba(0, 0, 0, 1), Qt.rgba(0.91, 0.47, 0.21, 1), Qt.rgba(0.91, 0.73, 0.21, 1),
        Qt.rgba(0.46, 0.82, 0.11, 1), Qt.rgba(0.11, 0.82, 0.82, 1), Qt.rgba(0.11, 0.55, 0.82, 1),
        Qt.rgba(0.8, 0.47, 0.84, 1), Qt.rgba(0.88, 0.44, 0.44, 1), Qt.rgba(1, 1, 1, 1)],
        // Gray Palette
        [Qt.rgba(0.1, 0.1, 0.1, 1), Qt.rgba(0.2, 0.2, 0.2, 1), Qt.rgba(0.3, 0.3, 0.3, 1),
        Qt.rgba(0.4, 0.4, 0.4, 1), Qt.rgba(0.5, 0.5, 0.5, 1), Qt.rgba(0.6, 0.6, 0.6, 1),
        Qt.rgba(0.7, 0.7, 0.7, 1), Qt.rgba(0.8, 0.8, 0.8, 1), Qt.rgba(0.9, 0.9, 0.9, 1)]
    ]

    // Copy of paletteList to restore edited values
    property var defaultPaletteList: [
        // Test Palette 1
        [Qt.rgba(0, 0, 0, 1), Qt.rgba(0.91, 0.47, 0.21, 1), Qt.rgba(0.91, 0.73, 0.21, 1),
        Qt.rgba(0.46, 0.82, 0.11, 1), Qt.rgba(0.11, 0.82, 0.82, 1), Qt.rgba(0.11, 0.55, 0.82, 1),
        Qt.rgba(0.8, 0.47, 0.84, 1), Qt.rgba(0.88, 0.44, 0.44, 1), Qt.rgba(1, 1, 1, 1)],
        // Gray Palette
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

    Component {
        id: paletteItem
        Item {
            id: paletteItemContainer
            height: leftButton.height
            width: height

            function refreshColor(rectIndex, newColor) {
                paletteGrid.itemAtIndex(rectIndex).color = newColor
            }

            function reloadPaletteColors(palette) {
                for(var i = 0; i < palette.length; i++) {
                    paletteGrid.itemAtIndex(i).color = palette[i]
                }
            }

            GridView {
                id: paletteGrid
                width: parent.width - items.baseMargins * 2
                height: width
                cellWidth: width * 0.33
                cellHeight: cellWidth
                anchors.centerIn: parent
                model: modelData
                delegate: Rectangle {
                    width: paletteGrid.cellWidth
                    height: paletteGrid.cellHeight
                    color: paletteGrid.model[index]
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
            colorsPanel.loadPaletteToButtons(index)
            colorsPanel.selectColor(colorButtonsGrid.currentItem.buttonColor)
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
                highlight: Rectangle {
                    height: leftButton.height
                    width: height
                    color: "transparent"
                    border.color: items.contentColor
                    border.width: 2 * ApplicationInfo.ratio
                    x: paletteListView.currentItem.x
                    y: paletteListView.currentItem.y
                }
                highlightFollowsCurrentItem: false
                clip: true
                model: paletteList
                delegate: paletteItem
                currentIndex: 0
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
        id: colorControlsArea
        anchors.top: panelVerticalSpacer.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: panelHorizontalSpacer.left
        anchors.margins: items.baseMargins

        property int colorControlsHeight:  (width - items.baseMargins * 4) * 0.2

        Column {
            anchors.fill: parent
            spacing: items.baseMargins

            Item {
                id: selectedColor
                width: parent.width
                height: colorControlsArea.colorControlsHeight

                GCText {
                    id: selectedColorTitle
                    text: qsTr("Selected Color")
                    color: items.contentColor
                    width: parent.width * 0.3
                    height: parent.height
                    fontSize: regularSize
                    fontSizeMode: Text.Fit
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                }

                Rectangle {
                    id: selectedColorRectangle
                    anchors.left: selectedColorTitle.right
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: items.baseMargins
                    radius: items.baseMargins
                    color: items.selectedForegroundColor
                    border.color: items.contentColor
                    border.width: 2 * ApplicationInfo.ratio
                }

            }

            SliderColor {
                id: hueSelector
                //: Color hue
                title: qsTr("Hue", "color hue")
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0    ; color: Qt.hsva(0, 1, 1) }
                    GradientStop { position: 1 / 6; color: Qt.hsva(1 / 6, 1, 1) }
                    GradientStop { position: 2 / 6; color: Qt.hsva(2 / 6, 1, 1) }
                    GradientStop { position: 0.5  ; color: Qt.hsva(0.5, 1, 1) }
                    GradientStop { position: 4 / 6; color: Qt.hsva(4 / 6, 1, 1) }
                    GradientStop { position: 5 / 6; color: Qt.hsva(5 / 6, 1, 1) }
                    GradientStop { position: 1    ; color: Qt.hsva(1, 1, 0.5, 1) }
                }
                onValueChanged: (newValue) => {
                    var color = colorsPanel.paletteList[paletteListView.currentIndex][colorButtonsGrid.currentIndex]
                    color.hsvHue = newValue
                    colorsPanel.editSelectedColor(color)
                    console.log("edited palettes: " + paletteList)
                }
            }

            SliderColor {
                //: Color saturation
                id: saturationSelector
                title: qsTr("Saturation", "color saturation")
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0    ; color: Qt.hsva(items.selectedForegroundColor.hsvHue, 0, 1) }
                    GradientStop { position: 1    ; color: Qt.hsva(items.selectedForegroundColor.hsvHue, 1, 1) }
                }
                onValueChanged: (newValue) => {
                    var color = colorsPanel.paletteList[paletteListView.currentIndex][colorButtonsGrid.currentIndex]
                    if(color.hsvHue < 0) {
                        color.hsvHue = 0
                    }
                    color.hsvSaturation = newValue
                    colorsPanel.editSelectedColor(color)
                    console.log("edited palettes: " + paletteList)
                }
            }

            SliderColor {
                id: valueSelector
                //: Color value
                title: qsTr("Value", "color value")
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0    ; color: Qt.hsva(items.selectedForegroundColor.hsvHue,
                        items.selectedForegroundColor.hsvSaturation, 0) }
                    GradientStop { position: 1    ; color: Qt.hsva(items.selectedForegroundColor.hsvHue,
                        items.selectedForegroundColor.hsvSaturation, 1) }
                }
                onValueChanged: (newValue) => {
                    var color = colorsPanel.paletteList[paletteListView.currentIndex][colorButtonsGrid.currentIndex]
                    if(color.hsvHue < 0) {
                        color.hsvHue = 0
                    }
                    color.hsvValue = newValue
                    colorsPanel.editSelectedColor(color)
                    console.log("edited palettes: " + paletteList)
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
        id: colorButtonsArea
        anchors.top: panelVerticalSpacer.bottom
        anchors.bottom: parent.bottom
        anchors.left: panelHorizontalSpacer.right
        anchors.right: parent.right
        anchors.margins: items.baseMargins

        GCText {
            id: colorsTitle
            text: qsTr("Palette Colors")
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

                property alias buttonColor: buttonRectangle.color

                Rectangle {
                    id: buttonRectangle
                    width: colorButtonsGridArea.colorButtonsWidth - items.baseMargins * 2
                    height: colorButtonsGridArea.colorButtonsHeight - items.baseMargins * 2
                    radius: items.baseMargins
                    anchors.centerIn: parent
                    color: colorsPanel.paletteList[paletteListView.currentIndex][index]
                    border.color: items.contentColor
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        colorButtonsGrid.currentIndex = index
                        colorsPanel.selectColor(buttonRectangle.color)
                    }
                }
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
                highlight: Rectangle {
                    width: colorButtonsGridArea.colorButtonsWidth
                    height: colorButtonsGridArea.colorButtonsHeight
                    radius: items.baseMargins
                    border.color: items.contentColor
                    border.width: 2 * ApplicationInfo.ratio
                    x: colorButtonsGrid.currentItem ? colorButtonsGrid.currentItem.x : 0
                    y: colorButtonsGrid.currentItem ? colorButtonsGrid.currentItem.y : 0
                }
                highlightFollowsCurrentItem: false
                interactive: false
                model: 9
                delegate: colorButton
                currentIndex: 0
            }
        }

        Item {
            id: resetButtonArea
            height: 50 * ApplicationInfo.ratio
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: items.baseMargins

            GCText {
                id: resetPaletteTitle
                //: reload default colors for selected palette
                text: qsTr("Reset palette")
                color: items.contentColor
                width: parent.width * 0.5
                height: parent.height
                fontSize: regularSize
                fontSizeMode: Text.Fit
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: Text.Right
            }

            ActionButton {
                id: resetPaletteButton
                buttonSize: 50 * ApplicationInfo.ratio
                iconSource: "qrc:/gcompris/src/activities/sketch/resource/empty.svg"
                anchors.left: resetPaletteTitle.right
                anchors.leftMargin: items.baseMargins
                anchors.verticalCenter: parent.verticalCenter

                onButtonClicked: {
                    colorsPanel.resetSelectedPalette()
                }
            }
        }
    }
}
