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
import QtQml.Models 2.1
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
            id: wholeExerciseDisplay
            width: layoutArea.width * 0.5
            height: parent.height * 0.5
            anchors.left: layoutArea.left
                Column {
                    id: wholeExerciseDisplayContent
                    Repeater {
                            model: dataListModel
                            delegate:
                            Item {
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

       Item {
            id: selectedAnswerArea
            height: layoutArea.height * 0.1
            width: layoutArea.width
            anchors.bottom: symbolSelectionRow.top
            anchors.bottomMargin: items.size
            anchors.topMargin: 20 * ApplicationInfo.ratio
                GCText {
                    id:leftHandSideHighlightDisplay
                }

                Rectangle {
                        id: inputAreaHighlightDisplay
                }

                GCText {
                    id:rightHandSideHighlightDisplay
                }
        }

        Item {
            id: symbolSelectionRow
            height: layoutArea.height * 0.1
            width: layoutArea.width
            anchors.bottom: bar.top
            anchors.bottomMargin: 30 * ApplicationInfo.ratio
            Row {
                height: parent.height
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: items.size
                GCButton {
                    id: lessThanSign
                }

                GCButton {
                    id: equalSign
                }

                GCButton {
                    id: greaterThanSign
                }
            }
        }

        BarButton {
            id: okButton
            source: "qrc:/gcompris/src/core/resource/bar_ok.svg"
            height: items.size
            width: items.size
            visible: items.numOfRowsSelected == dataListModel.count
            anchors {
                right: parent.right
                rightMargin: 20
                bottom: bar.top
            }
            onClicked: {
                Activity.checkAnswer();
            }
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        DialogChooseLevel {
            id: dialogActivityConfig
            currentActivity: activity.activityInfo

            onSaveData: {
                levelFolder = dialogActivityConfig.chosenLevels
                currentActivity.currentLevels = dialogActivityConfig.chosenLevels
                ApplicationSettings.setCurrentLevels(currentActivity.name, dialogActivityConfig.chosenLevels)
                // restart activity on saving
                background.start()
            }
            onClose: {
                home()
            }
            onStartActivity: {
                background.start()
            }
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home | level | activityConfig }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onPreviousLevelClicked: Activity.previousLevel()
            onNextLevelClicked: Activity.nextLevel()
            onHomeClicked: activity.home()
            onActivityConfigClicked: {
                displayDialog(dialogActivityConfig)
            }
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(Activity.nextLevel)
        }
    }

}
