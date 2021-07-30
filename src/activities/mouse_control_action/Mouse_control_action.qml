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
            property GCSfx audioEffects: activity.audioEffects
            property alias background: background
            property alias bar: bar
            property alias bonus: bonus
        }

        onStart: {
            Activity.start(items);
            resetDuckPosition();
        }
        onStop: { Activity.stop() }

        Item {
            id: mainArea
            width: background.width - duckColumn.width - arrowsArea.width
            height: background.height - bar.height
            anchors.left: duckColumn.right

            readonly property double rightDirectionLimit: mainArea.width - mainDuck.width * 1.3
            readonly property double downDirectionLimit: mainArea.height - mainDuck.height

            property alias mainDuckX: mainDuck.x
            property alias mainDuckY: mainDuck.y

            Image {
                id: mainDuck
                source: "qrc:/gcompris/src/activities/colors/resource/blue_duck.svg"
                sourceSize.width: 0.12 * parent.width
                sourceSize.height: 0.13 * parent.height
            }

            MouseArea {
                id: mouseMovement
                anchors.fill: parent
                enabled: false
                hoverEnabled: true

                property real startX: 0
                property real startY: 0

                onPositionChanged: {
                    // Comparing the current mouse position with the previous mouse position
                    var moveX = mouseX - startX
                    var moveY = mouseY - startY

                    background.movingMainDuck(moveX,moveY)

                    startX = mouseX
                    startY = mouseY
                }
            }

            Behavior on x { PropertyAnimation { duration: 500 } }
            Behavior on y { PropertyAnimation { duration: 500 } }
        }

        MultiPointTouchArea {
            id: touchArea
            anchors.fill: parent

            property real previousX
            property real previousY

            onPressed: {
                for(var i in touchPoints) {
                    var touch = touchPoints[i]
                    previousX = touch.startX
                    previousY = touch.startY
                }
            }

            onTouchUpdated: {
                for(var i in touchPoints) {
                    var touch = touchPoints[i]
                    var moveX = touch.x - previousX;
                    var moveY = touch.y - previousY;
                    background.movingMainDuck(moveX,moveY)

                    previousX = touch.x
                    previousY = touch.y
                }
            }

            onReleased: {
                for(var i in touchPoints) {
                    var touch = touchPoints[i]

                    if(touch.x === touch.startX && touch.y === touch.startY) {
                        var ducksPoint = parent.mapToItem(duckColumn, touch.x, touch.y);
                        var ducksBlock = duckColumn.childAt(ducksPoint.x, ducksPoint.y);

                        var arrowsPoint = parent.mapToItem(arrowsArea, touch.x, touch.y);
                        var arrowsBlock = arrowsArea.childAt(arrowsPoint.x, arrowsPoint.y);

                        if(arrowsBlock) {
                            if(arrowsArea.contains(arrowsPoint.x, arrowsPoint.y, arrowsArea.upArrow)) {
                                background.movingMainDuck(0, -mainArea.downDirectionLimit)
                            }
                            else if(arrowsArea.contains(arrowsPoint.x, arrowsPoint.y, arrowsArea.downArrow)) {
                                background.movingMainDuck(0, mainArea.downDirectionLimit)
                            }
                            else if(arrowsArea.contains(arrowsPoint.x, arrowsPoint.y, arrowsArea.leftArrow)) {
                                background.movingMainDuck(-mainArea.rightDirectionLimit, 0);
                            }
                            else if(arrowsArea.contains(arrowsPoint.x, arrowsPoint.y, arrowsArea.rightArrow)) {
                                background.movingMainDuck(mainArea.rightDirectionLimit, 0);
                            }
                            else {
                                items.audioEffects.play('qrc:/gcompris/src/core/resource/sounds/win.wav')
                            }
                        }
                        else if(ducksBlock) {
                            var startDuckColumn = duckColumn.y
                            var duckHeight = duckColumn.height * 0.15 + duckColumn.spacing
                            var currentDuck = Math.floor(Math.abs(touch.y - startDuckColumn) / duckHeight)
                            ducksBlock.playAudio(currentDuck);
                        }
                        else {
                            pressCircle.x = touch.x - pressCircle.width / 2
                            pressCircle.y = touch.y - pressCircle.height / 2
                            pressCircle.visible = true
                        }
                    }
                }
            }
        }

        function movingMainDuck(moveX, moveY) {
            if(mainArea.mainDuckX + moveX >= mainArea.rightDirectionLimit) {
                mainArea.mainDuckX = mainArea.rightDirectionLimit
            }
            else if(mainArea.mainDuckX + moveX <= 0) {
                mainArea.mainDuckX = 0;
            }
            else {
                mainArea.mainDuckX += moveX;
            }

            if(mainArea.mainDuckY + moveY >= mainArea.downDirectionLimit) {
                mainArea.mainDuckY = mainArea.downDirectionLimit
            }
            else if(mainArea.mainDuckY + moveY <= 0) {
                mainArea.mainDuckY = 0;
            }
            else {
                mainArea.mainDuckY += moveY;
            }
        }

        // Area for displaying the 4 arrows.
        Item {
            id: arrowsArea
            width: parent.width * 0.15
            height: parent.height * 0.2
            anchors.top: parent.top
            anchors.right: parent.right

            Rectangle {
                anchors.fill: parent
                color: "transparent"
            }

            property alias upArrow: upArrow
            property alias leftArrow: leftArrow
            property alias downArrow: downArrow
            property alias rightArrow: rightArrow

            function contains(x, y, dest) {
                return (x > dest.x && x < dest.x + dest.width &&
                        y > dest.y && y < dest.y + dest.height);
            }

            Image {
                id: upArrow
                source: "qrc:/gcompris/src/activities/mouse_control_action/resource/arrow.svg"
                sourceSize.width: 0.2 * arrowsArea.width
                sourceSize.height: 0.25* arrowsArea.height
                anchors.top: arrowsArea.top
                anchors.topMargin: 0.05 * arrowsArea.height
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
                model: Activity.duckImages
                anchors.fill: parent

                property int currentIndex: 0
                property bool isClicked: false
                property string audioSource

                function playAudio(index) {
                    imageRepeater.currentIndex = index
                    imageRepeater.isClicked = true
                    if(index === 0) {
                        audioSource = 'qrc:/gcompris/src/core/resource/sounds/bleep.wav';
                    }
                    else if(index === 1) {
                        audioSource = 'qrc:/gcompris/src/core/resource/sounds/brick.wav';
                    }
                    else if(index === 2) {
                        audioSource = 'qrc:/gcompris/src/core/resource/sounds/flip.wav';
                    }
                    else {
                        audioSource = 'qrc:/gcompris/src/core/resource/sounds/crash.wav';
                    }
                    items.audioEffects.play(audioSource);
                }

                Image {
                    id: duckImage
                    source: "qrc:/gcompris/src/activities/colors/resource/" + modelData
                    sourceSize.width: imageRepeater.width
                    sourceSize.height: imageRepeater.height * 0.15

                    SequentialAnimation {
                        id: anim
                        running: Activity.duckImages[imageRepeater.currentIndex] === modelData && imageRepeater.isClicked
                        loops: 5
                        NumberAnimation {
                            target: duckImage
                            property: "rotation"
                            from: -10; to: 10
                            duration: 400 + Math.floor(Math.random() * 400)
                            easing.type: Easing.InOutQuad
                        }
                        NumberAnimation {
                            target: duckImage
                            property: "rotation"
                            from: 10; to: -10
                            duration: 400 + Math.floor(Math.random() * 400)
                            easing.type: Easing.InOutQuad
                        }
                        onRunningChanged: {
                            if(running == false) {
                                rotation = 0;
                                imageRepeater.isClicked = false
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: pressCircle
            width: parent.width * 0.03
            height: pressCircle.width
            color: "#ff77a9"
            border.width: 0.02 * pressCircle.width
            visible: false
            radius: 100
        }

        onWidthChanged: {
            resetDuckPosition()
            pressCircle.visible = false;
        }

        onHeightChanged: {
            resetDuckPosition()
            pressCircle.visible = false;
        }

        function resetDuckPosition() {
            mainArea.mainDuckX = mainArea.width / 2
            mainArea.mainDuckY = mainArea.height / 2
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
