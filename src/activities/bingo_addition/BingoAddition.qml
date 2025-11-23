/* GCompris - bingo_addition.qml
 *
 * SPDX-FileCopyrightText: 2025 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import core 1.0

import "../../core"
import "bingo_addition.js" as Activity

ActivityBase {
    id: activity
    property int mode: 0        // 0 addition, 1 subtraction, 2 multiplication, 3 division

    onStart: focus = true
    onStop: {}

    pageComponent: Rectangle {
        id: activityBackground
        anchors.fill: parent
        color: "#ABCDEF"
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
            property alias activityBackground: activityBackground
            property int currentLevel: activity.currentLevel
            property alias bonus: bonus
            property var levels: activity.datasets
            property int subLevelCount: 0
            property int currentSubLevel: 0

            property alias cellModel: cellModel
            property alias theQuestion: theQuestion.text
            property alias board: board
            property alias goodAnswerSound: goodAnswerSound
            property alias badAnswerSound: badAnswerSound
            property alias score: score
            property alias progressTimer: progressTimer
            property alias progressBar: progressBar

            property int mode: activity.mode
            property int boardSize: 5
            property real cellSize: (activityBackground.height - bar.height) / (boardSize + 2)
            property int indexCellList: 0
            property int lastIndex: 0
            property int duration: 10
            property bool animationRunning: false
        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        GCSoundEffect {
            id: goodAnswerSound
            source: "qrc:/gcompris/src/core/resource/sounds/completetask.wav"
        }

        GCSoundEffect {
            id: badAnswerSound
            source: "qrc:/gcompris/src/core/resource/sounds/crash.wav"
        }

        ListModel { id: cellModel }

        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: 20
            anchors.bottomMargin:  bar.height + 20

            Grid {
                id: board
                Layout.alignment: Qt.AlignHCenter
                columns: items.boardSize
                rows: items.boardSize
                spacing: 2
                Repeater {
                    model: cellModel
                    Rectangle {
                        id: oneCell
                        property bool found: found_
                        property bool failed: failed_
                        property bool flash: flash_     // When all cells are found
                        property bool blink: blink_
                        width: items.cellSize
                        height: items.cellSize
                        color: flash ? "yellow" : found ? "burlywood" : failed ? "lightslategray" : blink ? "burlywood" : "beige"
                        radius: 5
                        GCText {
                            anchors.fill: parent
                            anchors.centerIn: parent
                            text: value_
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            enabled: !items.animationRunning && progressTimer.running && !found && !failed && !flash
                            onClicked: Activity.checkAnswer(index, value_)
                        }
                        onBlinkChanged: {
                            if (blink)
                                errorCell.restart()
                        }
                        SequentialAnimation {
                            id: errorCell
                            running: false
                            ScriptAction { script: items.animationRunning = true }
                            NumberAnimation { target: oneCell; property: "rotation"; to: 10; duration: 500 }
                            NumberAnimation { target: oneCell; property: "rotation"; to: -10; duration: 500 }
                            NumberAnimation { target: oneCell; property: "rotation"; to: 0; duration: 500 }
                            ScriptAction { script: {
                                    items.cellModel.setProperty(items.lastIndex, "blink_", false)
                                    items.animationRunning = false
                                }
                            }
                        }
                    }
                }
                SequentialAnimation {
                    id: errorGrid
                    running: false
                    NumberAnimation { target: board; property: "scale"; to: 0.8; duration: 600 }
                    PauseAnimation { duration: 600 }
                    NumberAnimation { target: board; property: "scale"; to: 1.0; duration: 600 }
                    ScriptAction { script: Activity.initLevel() }
                }
                function startAnimation() {
                    errorGrid.restart();
                }
            }

            Timer {
                id: progressTimer
                interval: 100
                repeat: true
                onTriggered: {
                    progressBar.value++
                    if (progressBar.value === progressBar.to)
                        Activity.timedOut()
                }
            }

            GCProgressBar {
                id: progressBar
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 3 * board.width / 4
                Layout.preferredHeight: items.cellSize / 4
                opacity: progressTimer.running ? true : false
                from: 0
                value: 0
                to: items.duration * 1000 / progressTimer.interval
            }

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 3 * board.width / 4
                Layout.preferredHeight: items.cellSize
                color: "beige"
                radius: 5
                GCText {
                    id: theQuestion
                    anchors.fill: parent
                    anchors.centerIn: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                GCButton {  // overlaying button
                    id: readyButton
                    anchors.fill: parent
                    anchors.centerIn: parent
                    text: qsTr("Ready")
                    theme: "highContrast"
                    visible: !progressTimer.running
                    onClicked: Activity.askQuestion()
                }
            }
        }

        // Debug tools
        // ComboBox {
        //     anchors.right: parent.right
        //     anchors.bottom: parent.bottom
        //     anchors.margins: 5
        //     model: [ qsTr("Addition"), qsTr("Subtraction"), qsTr("Multiplication"), qsTr("Division")]
        //     currentIndex: items.mode
        //     onCurrentIndexChanged: {
        //         activity.mode = currentIndex
        //     }
        // }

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
            }
            onClose: {
                home()
            }
            onStartActivity: {
                activityBackground.stop()
                activityBackground.start()
            }
        }

        Score {
            id: score
            numberOfSubLevels: items.subLevelCount
            currentSubLevel: items.currentSubLevel
            anchors.top: undefined
            anchors.bottom: activityBackground.bottom
            anchors.bottomMargin: bar.height * 1.5
            anchors.right: activityBackground.right
            anchors.rightMargin: GCStyle.baseMargins
            onStop: Activity.nextSubLevel()
        }

        Bar {
            id: bar
            level: items.currentLevel + 1
            content: BarEnumContent { value: help | home | level | activityConfig }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onPreviousLevelClicked: Activity.previousLevel()
            onNextLevelClicked: Activity.nextLevel()
            onHomeClicked: activity.home()
            onActivityConfigClicked: displayDialog(dialogActivityConfig)
        }

        Bonus {
            id: bonus
            Component.onCompleted: {
                win.connect(Activity.nextLevel)
                loose.connect(Activity.initLevel)
            }
        }
    }

}
