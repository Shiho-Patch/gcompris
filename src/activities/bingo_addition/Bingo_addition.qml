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

            property alias cellModel: cellModel
            property alias theQuestion: theQuestion.text

            property int mode: 3        // 0 addition, 1 subtraction, 2 multiplication, 3 division
            property real cellSize: (activityBackground.height - bar.height) / 7
            property int currentCell: 0
        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        ListModel { id: cellModel }

        RowLayout {
            anchors.fill: parent
            anchors.topMargin: 20
            anchors.bottomMargin:  bar.height + 20
            Grid {
                id: board
                Layout.alignment: Qt.AlignHCenter
                columns: 5
                spacing: 2
                Repeater {
                    // model: 25
                    model: cellModel
                    Rectangle {
                        property bool found: found_
                        property bool failed: failed_
                        width: items.cellSize
                        height: items.cellSize
                        color: found ? "burlywood" : failed ? "black" : "beige"
                        radius: 4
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
                            onClicked: (mouse) => {
                                           switch (items.mode) {
                                               case 0:
                                               Activity.buildAddition(value_)
                                               break
                                               case 1:
                                               Activity.buildSubtraction(value_)
                                               break
                                               case 2:
                                               Activity.buildMultiplication(value_)
                                               break
                                               case 3:
                                               Activity.buildDivision(value_)
                                               break
                                           }
                                           if (mouse.button === Qt.RightButton)
                                           failed = true
                                           else
                                           found = true
                                       }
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
                ColumnLayout {
                    GCText {
                        text: "The question is"
                    }
                    GCText {
                        id: theQuestion
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }
        }

        // Debug tools
        ComboBox {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            model: [ qsTr("Addition"), qsTr("Subtraction"), qsTr("Multiplication"), qsTr("Division")]
            currentIndex: items.mode
            onCurrentIndexChanged: {
                items.mode = currentIndex
                Activity.initLevel()    // Trigger en js error, but will be removed soon
            }
        }


        DialogHelp {
            id: dialogHelp
            onClose: home()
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
            Component.onCompleted: win.connect(Activity.nextLevel)
        }
    }

}
