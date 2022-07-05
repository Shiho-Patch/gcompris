/* GCompris - Comparator.qml
 *
 * SPDX-FileCopyrightText: 2022 Aastha Chauhan <aastha.chauhan01@gmail.com>
 *
 * Authors:
 *   Aastha Chauhan <aastha.chauhan01@gmail.com>
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12
import GCompris 1.0
import QtQml.Models 2.12
import QtQuick.Controls 2.12

import "../../core"
import "comparator.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image{
        id: background
        source: "qrc:/gcompris/src/activities/checkers/resource/background-wood.svg"
        anchors.centerIn: parent
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize.height: height
        signal start
        signal stop

        Component.onCompleted: {
            activity.start.connect(start)
            activity.stop.connect(stop)
        }

        // Add here the QML items you need to access in javascript
        QtObject {
            id: items
            property Item main: activity.main
            property alias background: background
            property alias bar: bar
            property alias bonus: bonus
            readonly property var levels: activity.datasetLoader.data
            property alias dataListModel: dataListModel
            property int selected: -1
            property double spacing: 50
            property double size: 90
            property int step: 0
            property int numOfRowsSelected: 0

        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        Item {
            id: layoutArea
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                bottom: bar.top
                bottomMargin: bar.height * 0.2
            }
        }

        ListModel {
            id: dataListModel
        }
        Item {
            id: excerciseSelector
            width: layoutArea.width * 0.5
            height: parent.height * 0.5
            anchors.right: layoutArea.right
                Column {
                    id: excerciseSelectorZoneContent
                    spacing: 5
                    anchors.right: parent
                    width: parent.width
                    Repeater {
                            model: dataListModel
                            delegate:
                            Item {
                                height: items.size
                                width: parent.width
                                property int index: DelegateModel.itemsIndex
                                Rectangle {
                                    id: mathSymbolDisplay
                                    height: items.size
                                    width: items.size
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    radius: 10
                                    color: "orange"
                                    border.width : 20
                                    border.color: "#E8E8E8"
                                    GCText {
                                        color: "#FFFFFF"
                                        text: symbol
                                        font.bold: true
                                        anchors.fill : parent
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                if (items.selected > -1 ) {
                                                dataListModel.get(items.selected).currentlySelected = false
                                                items.selected = index
                                                dataListModel.get(items.selected).currentlySelected = true
                                                }
                                            items.step = dataListModel.get(items.selected).symbol === "" && items.selected !== -1 ? 0 : 1
                                            }
                                        }
                                    }
                                }

                                GCText {
                                    id: rightHandSideCharDisplay
                                    anchors.left: mathSymbolDisplay.right
                                    anchors.leftMargin: items.size
                                    color: currentlySelected === true ? "orange" : "white"
                                    font.bold : currentlySelected === true ? true : false
                                    text: rightHandSide
                                    fontSize: mediumSize
                                        MouseArea{
                                        anchors.fill: parent
                                        onClicked: {
                                            if (items.selected > -1 ) {
                                            dataListModel.get(items.selected).currentlySelected = false
                                            items.selected = index
                                            dataListModel.get(items.selected).currentlySelected = true
                                            }
                                        items.step = dataListModel.get(items.selected).symbol === "" && items.selected !== -1 ? 0 : 1
                                        }
                                    }
                                }
                                GCText {
                                    id: leftHandSideCharDisplay
                                    color: currentlySelected === true ? "orange" : "#FFFFFF"
                                    font.bold : currentlySelected === true ? true : false
                                    anchors.right: mathSymbolDisplay.left
                                    anchors.rightMargin: items.size
                                    text: leftHandSide
                                    fontSize: mediumSize
                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: {
                                            if (items.selected > -1 ) {
                                            dataListModel.get(items.selected).currentlySelected = false
                                            items.selected = index
                                            dataListModel.get(items.selected).currentlySelected = true
                                            }
                                            items.step = dataListModel.get(items.selected).symbol === "" && items.selected !== -1 ? 0 : 1
                                        }
                                    }
                                }
                            }
                        }
                    }
                Item {
                    id: excerciseSelector
                    width: layoutArea.width * 0.5
                    height: parent.height * 0.5
                    anchors.right: layoutArea.right
                        Column {
                            id: excerciseSelectorZoneContent
                            spacing: 5
                            anchors.right: parent
                            width: parent.width
                            Repeater {
                                    model: dataListModel
                                    delegate:
                                    Item {
                                        height: items.size
                                        width: parent.width
                                        property int index: DelegateModel.itemsIndex
                                        Rectangle {
                                            id: mathSymbolDisplay
                                        }

                                        GCText {
                                            id: rightHandSideCharDisplay
                                        }
                                        GCText {
                                            id: leftHandSideCharDisplay
                                        }
                                    }
                                }
                            }
                        Item {
                            id: upDownButtonSet
                            height: layoutArea.height * 0.1
                            width: layoutArea.width
                            anchors.top: excerciseSelector.bottom
                            anchors.topMargin: 20 * ApplicationInfo.ratio
                            anchors.right: layoutArea.right
                            Row {
                                spacing: items.spacing
                                anchors.right: parent.right
                                BarButton {
                                    id: upButton
                                    source: "qrc:/gcompris/src/activities/path_encoding/resource/arrow.svg"
                                    sourceSize.height: parent.height
                                    rotation: -90
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: width * 0.5
                                        color: "#FFFFFF"
                                        border.color: "#000000"
                                        border.width: 4
                                        opacity: 0.2
                                    }
                                    onClicked: {
                                        if (items.selected > -1 ){
                                                dataListModel.get(items.selected).currentlySelected = false
                                                items.selected --
                                                dataListModel.get(items.selected).currentlySelected = true
                                        }
                                        items.step = dataListModel.get(items.selected).symbol === "" && items.selected !== -1 ? 0 : 1
                                    }
                                }

                                BarButton {
                                    id: downButton
                                    source: "qrc:/gcompris/src/activities/path_encoding/resource/arrow.svg"
                                    sourceSize.height: parent.height
                                    rotation: +90
                                    Rectangle {
                                        anchors.fill: parent
                                        radius: width * 0.5
                                        color: "#FFFFFF"
                                        border.color: "#000000"
                                        border.width: 4
                                        opacity: 0.2
                                    }
                                    onClicked: {
                                        if (items.selected < (dataListModel.count - 1)){
                                                if(items.selected > -1 ) dataListModel.get(items.selected).currentlySelected = false
                                                items.selected ++
                                                dataListModel.get(items.selected).currentlySelected = true
                                        }
                                        items.step = dataListModel.get(items.selected).symbol === "" ? 0 : 1

                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

