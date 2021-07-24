/* GCompris - mouse_control_action.qml
 *
 * SPDX-FileCopyrightText: 2021 Mariam Fahmy <mariamfahmy66@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "mouse_control_action.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        source: "qrc:/gcompris/src/activities/colors/resource/background.svg"
        sourceSize.width: width
        sourceSize.height: height
        fillMode: Image.PreserveAspectCrop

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
        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        Item {
            id: mainArea
            width: background.width - duckColumn.width
            height: background.height
            anchors.left: duckColumn.right

            readonly property double rightDirectionLimit: mainArea.width - mainDuck.width * 1.3
            readonly property double downDirectionLimit: mainArea.height - mainDuck.height

            states: [
                State {
                    name: "upDirection"
                    PropertyChanges {
                        target: upArrow
                        scale: 1.3
                    }
                    PropertyChanges {
                        target: mainDuck
                        y: mouseMovements.mouseY < 0 ? 0 : mouseMovements.mouseY
                    }
                },
                State {
                    name: "rightDirection"
                    PropertyChanges {
                        target: rightArrow
                        scale: 1.3
                    }
                    PropertyChanges {
                        target: mainDuck
                        x: mouseMovements.mouseX > mainArea.rightDirectionLimit ? mainArea.rightDirectionLimit : mouseMovements.mouseX
                    }
                },
                State {
                    name: "downDirection"
                    PropertyChanges {
                        target: downArrow
                        scale: 1.3
                    }
                    PropertyChanges {
                        target: mainDuck
                        y: mouseMovements.mouseY > mainArea.downDirectionLimit ? mainArea.downDirectionLimit : mouseMovements.mouseY
                    }
                },
                State {
                    name: "leftDirection"
                    PropertyChanges {
                        target: leftArrow
                        scale: 1.3
                    }
                    PropertyChanges {
                        target: mainDuck
                        x: mouseMovements.mouseX < 0 ? 0 : mouseMovements.mouseX
                    }
                }
            ]

            transitions: Transition {
                NumberAnimation { properties: "x,y"; duration: 2000 }
            }

            // Area for displaying the 4 arrows.
            Item {
                id: arrowsArea
                width: mainArea.width * 0.25
                height: mainArea.height * 0.25
                anchors.top: mainArea.top
                anchors.right: mainArea.right
                anchors.rightMargin: 0.01 * mainArea.width

                Image {
                    id: upArrow
                    source: "qrc:/gcompris/src/activities/mouse_control_action/resource/arrow.svg"
                    sourceSize.width: 0.2 * arrowsArea.width
                    sourceSize.height: 0.25 * arrowsArea.height
                    anchors.top: arrowsArea.top
                    anchors.topMargin: 0.1 * arrowsArea.height
                    anchors.horizontalCenter: arrowsArea.horizontalCenter
                    rotation: -90
                }

                Image {
                    id: rightArrow
                    source: "qrc:/gcompris/src/activities/mouse_control_action/resource/arrow.svg"
                    sourceSize.width: 0.2 * arrowsArea.width
                    sourceSize.height: 0.25 * arrowsArea.height
                    anchors.left: upArrow.right
                    anchors.top: upArrow.bottom
                    rotation: 0
                }

                Image {
                    id: downArrow
                    source: "qrc:/gcompris/src/activities/mouse_control_action/resource/arrow.svg"
                    sourceSize.width: 0.2 * arrowsArea.width
                    sourceSize.height: 0.25 * arrowsArea.height
                    anchors.top: upArrow.bottom
                    anchors.topMargin: rightArrow.height
                    anchors.left: upArrow.left
                    rotation: 90
                }

                Image {
                    id: leftArrow
                    source: "qrc:/gcompris/src/activities/mouse_control_action/resource/arrow.svg"
                    sourceSize.width: 0.2 * arrowsArea.width
                    sourceSize.height: 0.25 * arrowsArea.height
                    anchors.right: upArrow.left
                    anchors.top: upArrow.bottom
                    rotation: 180
                }
            }

            Image {
                id: mainDuck
                source: "qrc:/gcompris/src/activities/colors/resource/blue_duck.svg"
                sourceSize.width: 0.12 * parent.width
                sourceSize.height: 0.13 * parent.height
                x: parent.width / 2
                y: parent.height / 2
            }

            MouseArea {
                id: mouseMovements
                anchors.fill: parent
                //drag.target: mainDuck

                property real prevMouseX: mainDuck.x
                property real prevMouseY: mainDuck.y

                onPressed: {
                    specifyDuckDirection()
                }

                function specifyDuckDirection() {
                    // Comparing the current mouse position with the previous mouse position
                    var diffX = mouseX - prevMouseX
                    var diffY = mouseY - prevMouseY

                    // Move the mainDuck to the left direction or the right direction.
                    if(Math.abs(diffX) > Math.abs(diffY)) {
                        if(diffX > 0) {
                            mainArea.state = "rightDirection"
                        }
                        else {
                            mainArea.state = "leftDirection"
                        }
                    }
                    else {
                        if(diffY > 0) {
                            mainArea.state = "downDirection"
                        }
                        else {
                            mainArea.state = "upDirection"
                        }
                    }

                    prevMouseX = mouseX
                    prevMouseY = mouseY
                }
            }
        }

        Column {
            id: duckColumn
            width: parent.width * 0.1
            height: parent.height - bar.height
            anchors.left: parent.left
            anchors.leftMargin: 0.05 * parent.height
            anchors.top: parent.top
            anchors.topMargin: 0.07 * parent.height
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0.05 * parent.height

            Repeater {
                id: imageRepeater
                model: ["red_duck.svg", "purple_duck.svg", "orange_duck.svg", "grey_duck.svg"]
                anchors.fill: parent

                Image {
                    id: duckImage
                    source: "qrc:/gcompris/src/activities/colors/resource/" + modelData
                    sourceSize.width: imageRepeater.width
                    sourceSize.height: imageRepeater.height * 0.15
                }
            }
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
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
