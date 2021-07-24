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
        source: "qrc:/gcompris/src/activities/smallnumbers2/resource/background.svg"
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
            id: arrowsArea
            width: background.width * 0.25
            height: background.height * 0.25
            anchors.top: background.top
            anchors.right: background.right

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
            sourceSize.width: 0.1 * parent.width
            sourceSize.height: 0.15 * parent.height
            anchors.centerIn: parent
        }

        Column {
            id: duckColumn
            width: mainDuck.width
            height: mainDuck.height * 5
            anchors.left: parent.left
            anchors.leftMargin: 0.05 * parent.height
            anchors.top: parent.top
            anchors.topMargin: 0.07 * parent.height
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0.3 * mainDuck.height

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
