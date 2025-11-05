/* GCompris - bingo_addition.qml
 *
 * SPDX-FileCopyrightText: 2025 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import "../../core"
import "bingo_addition.js" as Activity

ActivityBase {
    id: activity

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

            property int mode: 0        // 0 addition, 1 subtraction, 2 multiplication, 3 division
            property int boardSize: 5
            property real cellSize: (activityBackground.height - bar.height) / (boardSize + 2)
            property int indexCellList: 0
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

        RowLayout {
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
                        property bool found: found_
                        property bool failed: failed_
                        property bool flash: flash_
                        width: items.cellSize
                        height: items.cellSize
                        color: flash ? "yellow" : failed ? "lightslategray" : found ? "burlywood" :  "beige"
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
                            enabled: !found && !failed && !flash
                            onClicked: Activity.checkAnswer(index, value_)
                        }
                    }
                }
            }

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 3 * board.width / 4
                Layout.preferredHeight: board.height
                color: "beige"
                radius: 5
                Column {
                    anchors.fill: parent
                    anchors.centerIn: parent
                    GCText {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: "The question is"
                    }
                    GCText {
                        id: theQuestion
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }

        // Debug tools
        ComboBox {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 5
            model: [ qsTr("Addition"), qsTr("Subtraction"), qsTr("Multiplication"), qsTr("Division")]
            currentIndex: items.mode
            onCurrentIndexChanged: {
                items.mode = currentIndex
                // Activity.initLevel()    // Trigger en js error, but will be removed soon
            }
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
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
            onStop: {
                Activity.nextSubLevel()
            }
        }

        Bar {
            id: bar
            level: items.currentLevel + 1
            content: BarEnumContent { value: help | home | level }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onPreviousLevelClicked: Activity.previousLevel()
            onNextLevelClicked: Activity.nextLevel()
            onHomeClicked: activity.home()
        }

        Bonus {
            id: bonus
            interval: 2000
            Component.onCompleted: {
                win.connect(Activity.nextLevel)
                loose.connect(Activity.initLevel)
            }
        }
    }

}
