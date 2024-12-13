/* GCompris - Adjacent_numbers.qml
 *
 * SPDX-FileCopyrightText: 2023 Alexandre Laurent <littlewhite.dev@gmail.com>
 * SPDX-FileCopyrightText: 2024 Timothée Giet <animtim@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12
import QtQml.Models 2.12

import GCompris 1.0
import "../../core"
import "adjacent_numbers.js" as Activity
import "qrc:/gcompris/src/core/core.js" as Core

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        source: "qrc:/gcompris/src/activities/chess/resource/background-wood.svg"
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        sourceSize.height: height
        signal start
        signal stop

        Component.onCompleted: {
            activity.start.connect(start)
            activity.stop.connect(stop)
            //intializing deselect array
            for (let i = 0; i < questionTilesModel.count; i++) {
                    items.deselectArray[i] = (questionTilesModel.get(i).value === '?') ? 1 : 0;
                }
            print("intial values in deselectArray is initialized to ",item.deselectArray);
        }

        QtObject {
            id: items
            property Item main: activity.main
            // UI elements
            property alias background: background
            property alias instruction: instruction
            property alias bar: bar
            property alias bonus: bonus
            property alias score: score
            property alias questionTilesModel: questionTilesModel
            property alias questionTilesFlow: questionTilesFlow
            property alias proposedTilesModel: proposedTilesModel
            property alias goodAnswerSound: goodAnswerSound
            property alias badAnswerSound: badAnswerSound
            // Row Selection: 0 for questionTiles, 1 for proposedTiles
            property int selectedRow: 1
            property int selectedTileIndex: 0 // Selected tile in the current row
            property int questionTileCount: questionTilesModel.count
            property int proposedTileCount: proposedTilesModel.count
            property var deselectArray: []


            signal tileDropped(int row, int index, string value)

            // Activity options
            property bool randomSubLevels: true // not presented to the user
            property bool immediateAnswer: true

            // Updated by JS
            property bool answerCompleted: false
            property bool buttonsEnabled: true

            readonly property var levels: activity.datasets.length !== 0 ? activity.datasets : null
        }
        property int baseMargins: 10 * ApplicationInfo.ratio

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        GCSoundEffect {
            id: goodAnswerSound
            source: "qrc:/gcompris/src/core/resource/sounds/win.wav"
        }

        GCSoundEffect {
            id: badAnswerSound
            source: "qrc:/gcompris/src/core/resource/sounds/crash.wav"
        }

        Rectangle {
            id: instructionArea
            opacity: 1
            radius: background.baseMargins
            color: "#373737"
            height: 40 * ApplicationInfo.ratio
            width: Math.min(320 * ApplicationInfo.ratio, parent.width - 2 * background.baseMargins)
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: background.baseMargins

            GCText {
                id: instruction
                wrapMode: TextEdit.WordWrap
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                height: parent.height - background.baseMargins
                width: parent.width - 2 * background.baseMargins
                fontSizeMode: Text.Fit
                color: 'white'
                anchors.centerIn: instructionArea
            }
        }

        Item {
            id: layoutArea
            anchors.top: instructionArea.bottom
            anchors.bottom: okButton.top
            anchors.left: background.left
            anchors.right: background.right
            anchors.margins: background.baseMargins
        }

        Item {
            id: questionArea
            z: 100
            anchors.top: layoutArea.top
            anchors.topMargin: background.baseMargins
            anchors.horizontalCenter: layoutArea.horizontalCenter
            width: layoutArea.width - background.baseMargins * 2
            height: (layoutArea.height  - background.baseMargins * 3) * 0.5
            property int tileSize: Core.fitItems(questionArea.width, questionArea.height, questionTilesModel.count) - background.baseMargins

            Rectangle {
                anchors.centerIn: parent
                width: questionTilesFlow.childrenRect.width + background.baseMargins
                height: questionTilesFlow.childrenRect.height + background.baseMargins
                color: items.selectedRow === 0 ? "#80E0E0E0" : "#80FFFFFF" //original #80FFFFFF changes made here --Ashutosh
                radius: height * 0.1
            }

            Item {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: background.baseMargins * 0.5
                anchors.horizontalCenterOffset: anchors.verticalCenterOffset
                width: questionTilesFlow.childrenRect.width + background.baseMargins
                height: questionTilesFlow.childrenRect.height + background.baseMargins
                DelegateModel {
                    id: questionTilesDelegateModel
                    model: ListModel {
                        id: questionTilesModel
                    }
                    delegate: DroppableTile {
                        width: Math.max(1, questionArea.tileSize)
                        onTileChanged: (newValue) => {
                            item.deselectArray[index] = (newValue === '?') ? -1 : 0;
                            print("deselectArray is updated via on tile changed signal");
                            Activity.updatePupilAnswer(index, newValue)
                        }
                    }
                }

                Flow {
                    id: questionTilesFlow
                    width: questionArea.width
                    height: questionArea.height
                    spacing: background.baseMargins

                    Repeater {
                        model: questionTilesDelegateModel
                    }
                }
            }
        }

        Item {
            id: proposedTilesArea
            z: 200
            anchors.bottom: layoutArea.bottom
            anchors.bottomMargin: background.baseMargins
            anchors.horizontalCenter: layoutArea.horizontalCenter
            height: questionArea.height
            width: questionArea.width

            property int tileSize: Core.fitItems(proposedTilesArea.width, proposedTilesArea.height, proposedTilesModel.count) - background.baseMargins

            Item {
                anchors.centerIn: parent
                width: proposedTilesFlow.childrenRect.width
                height: proposedTilesFlow.childrenRect.height
                DelegateModel {
                    id: proposedTilesDelegateModel
                    model: ListModel {
                        id: proposedTilesModel
                    }
                    delegate: DraggableTile {
                        width: Math.max(1, proposedTilesArea.tileSize)
                    }
                }

                Flow {
                    id: proposedTilesFlow
                    width: proposedTilesArea.width
                    height: proposedTilesArea.height
                    spacing: background.baseMargins

                    Repeater {
                        model: proposedTilesDelegateModel
                    }
                }
            }
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Score {
            id: score
            anchors.top: undefined
            anchors.bottom: background.bottom
            anchors.bottomMargin: bar.height * 1.5
            anchors.right: background.right
            anchors.rightMargin: background.baseMargins
            currentSubLevel: 0
            numberOfSubLevels: 10
            onStop: {
                Activity.nextSubLevel();
            }
        }

        BarButton {
            id: okButton
            anchors.right: score.left
            anchors.rightMargin: background.baseMargins
            anchors.verticalCenter: score.verticalCenter
            source: "qrc:/gcompris/src/core/resource/bar_ok.svg"
            width: 70 * ApplicationInfo.ratio
            onClicked: validateKey();
            enabled: visible && items.buttonsEnabled
            visible: !items.immediateAnswer && items.answerCompleted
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

        DialogChooseLevel {
            id: dialogActivityConfig
            currentActivity: activity.activityInfo

            onClose: home()

            onLoadData: {
                if(activityData && activityData["answerMode"]) {
                    items.immediateAnswer = activityData["answerMode"] == 1
                }
            }

            onSaveData: {
                levelFolder = dialogActivityConfig.chosenLevels
                currentActivity.currentLevels = dialogActivityConfig.chosenLevels
                ApplicationSettings.setCurrentLevels(currentActivity.name, dialogActivityConfig.chosenLevels)
            }

            onStartActivity: {
                background.stop()
                background.start()
            }
        }

        Keys.onPressed: {
            event.accepted = true;

            if (event.key === Qt.Key_Tab) {

                items.selectedRow = (items.selectedRow + 1) % 2;
                items.selectedTileIndex = 0;
            } else if (event.key === Qt.Key_Left) {

                const rowCount = items.selectedRow === 0 ? items.questionTileCount : items.proposedTileCount;
                items.selectedTileIndex = (items.selectedTileIndex - 1 + rowCount) % rowCount;
            } else if (event.key === Qt.Key_Right) {

                print("current tile index:", items.selectedTileIndex);

                const rowCount = items.selectedRow === 0 ? items.questionTileCount : items.proposedTileCount;
                items.selectedTileIndex = (items.selectedTileIndex + 1) % rowCount;
            } else if (event.key === Qt.Key_Space) {
                // Simulate tile drop using Space key
                print("Space key pressed. Selected Tile Index:", items.selectedTileIndex);

                if (items.selectedRow === 1) {
                    const selectedIndex = items.selectedTileIndex;
                    if (selectedIndex >= 0 && selectedIndex < proposedTilesModel.count) {
                        const selectedTile = proposedTilesModel.get(selectedIndex);
                        if (selectedTile) {
                            for (let i = 0; i < questionTilesModel.count; i++) {
                                const questionTile = questionTilesModel.get(i);
                                if (questionTile.value === "?") {
                                    // Update the '?' tile with the selected tile value
                                    questionTilesModel.setProperty(i, "value", selectedTile.value);
                                    print("Updated question tile at index", i, "with value:", selectedTile.value);
                                    items.tileDropped(0, i, selectedTile.value);

                                    break; // Exit loop after first match
                                }
                            }
                        }
                    }
                }
                else if (items.selectedRow === 0) {  // Only for question tiles
                           const selectedIndex = items.selectedTileIndex;
                           const canDrop = questionTilesModel.get(selectedIndex).canDrop;

                           print("Space key pressed. Selected row is 0  with can deselect:", canDrop);
                           if (canDrop) {
                               // Deselect by setting value to "?"
                               questionTilesModel.setProperty(selectedIndex, "value", "?");
                               //deselectArray[selectedIndex] = 0;  // Update the array to reflect deselection
                               print("Deselected tile at index", selectedIndex);
                           }
                       }

            }
        }

        Keys.onReturnPressed: validateKey();
        Keys.onEnterPressed: validateKey();

        function validateKey() {
            print("validate key is triggered");
           Activity.checkAnswer();
        }

        SequentialAnimation {
            id: okButtonAnimation
            running: false
            NumberAnimation { target: okButton; property: "scale"; to: 0.9; duration: 70 }
            NumberAnimation { target: okButton; property: "scale"; to: 1; duration: 70 }
        }
    }
}
