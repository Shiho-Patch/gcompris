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
            height: background.height - bar.height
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
                        y: 0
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
                        x: mainArea.rightDirectionLimit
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
                        y: mainArea.downDirectionLimit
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
                        x: 0
                    }
                }
            ]

            transitions: Transition {
                NumberAnimation {
                    target: mainDuck
                    properties: "x,y"
                    duration: 3000
                    onStarted: activity.audioEffects.play("qrc:/gcompris/src/core/resource/sounds/click.wav")
                }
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

            SequentialAnimation {
                id: anim
                running: true
                loops: Animation.Infinite
                NumberAnimation {
                    target: mainDuck
                    property: "rotation"
                    from: -10; to: 10
                    duration: 400 + Math.floor(Math.random() * 400)
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: mainDuck
                    property: "rotation"
                    from: 10; to: -10
                    duration: 400 + Math.floor(Math.random() * 400)
                    easing.type: Easing.InOutQuad
                }
            }

            MouseArea {
                id: mouseMovements
                anchors.fill: parent
                hoverEnabled: true

                onPressed: {
                    specifyDuckDirection()
                }

                onPositionChanged: {
                    specifyDuckDirection()
                }

                function specifyDuckDirection() {
                    // Comparing the current mouse position with the current duck position.
                    var diffX = mouseX - mainDuck.x
                    var diffY = mouseY - mainDuck.y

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
