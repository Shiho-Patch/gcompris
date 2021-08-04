/* GCompris - oware.qml
 *
 * SPDX-FileCopyrightText: 2021 Harsh Kumar <hadron43@yahoo.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9

import "../../core"
import "oware.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        anchors.fill: parent
        source: "qrc:/gcompris/src/activities/memory/resource/background.svg"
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
            property alias board: board
            property alias player1score: player1score
            property alias player2score: player2score
            property alias hand1: hand1
            property alias hand2: hand2
            property alias animationSeed: animationSeed
            property bool isDistributionAnimationPlaying: false
        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        Item {
            id: topPanel
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            height: Math.min(parent.height / 6, parent.width / 6)

            ScoreItem {
                id: player1score
                player: 1
                height: topPanel.height / 1.5
                width: height*11/8
                anchors {
                    top: topPanel.top
                    topMargin: 5
                    left: topPanel.left
                    leftMargin: 5
                }
                playerImageSource: Activity.url + "player_1.svg"
                backgroundImageSource: Activity.url + "score_1.svg"
            }
            
            Pit {
                id: hand1
                responsive: false
                label: false
                seeds: 0
                width: topPanel.height - 2 * anchors.topMargin
                anchors {
                    top: topPanel.top
                    topMargin: 10
                    left: player1score.right
                    leftMargin: 10 + 0.4 * player1score.width
                }
            }

            ScoreItem {
                id: player2score
                player: 2
                height: topPanel.height / 1.5
                width: height*11/8
                anchors {
                    top: topPanel.top
                    topMargin: 5
                    right: topPanel.right
                    rightMargin: 5
                }
                playerImageSource: Activity.url + "player_2.svg"
                backgroundImageSource: Activity.url + "score_2.svg"
                playerScaleOriginX: player2score.width
            }

            Pit {
                id: hand2
                responsive: false
                label: false
                seeds: 0
                width: topPanel.height - 2 * anchors.topMargin
                anchors {
                    top: topPanel.top
                    topMargin: 10
                    right: player2score.left
                    rightMargin: 10 + 0.4 * player2score.width
                }
            }
        }

        Item {
            id: layoutArea
            anchors {
                top: topPanel.bottom
                left: parent.left
                right: parent.right
                bottom: bar.top
            }
        }

        Board {
            id: board
            anchors {
                horizontalCenter: layoutArea.horizontalCenter
                verticalCenter: layoutArea.verticalCenter
            }
            width: Math.min(layoutArea.width / 7, layoutArea.height / 5) * 6
        }

        Rectangle {
            id: animationSeed
            visible: false
            height: width
            radius: width / 2
            color: 'black'
            property Pit fromPit
            property Pit toPit

            signal startAnimation(Pit from, Pit to)

            onStartAnimation: {
                items.isDistributionAnimationPlaying = true
                fromPit = from
                toPit = to

                var fromPos = Activity.getGlobalPos(fromPit)
                x = fromPos[0] + fromPit.width / 2
                y = fromPos[1] + fromPit.width / 2

                var toPos = Activity.getGlobalPos(toPit)
                xAnim.to = toPos[0] + toPit.width / 2
                yAnim.to = toPos[1] + toPit.width / 2

                width = fromPit.getSeedSize()
                sizeAnim.to = toPit.getSeedSize()

                visible = true
                fromPit.seeds = fromPit.seeds - 1
                parallelAnimation.running = true
            }

            ParallelAnimation {
                id: parallelAnimation
                NumberAnimation {
                    id: xAnim
                    target: animationSeed
                    property: "x"
                    duration: 1000
                }
                NumberAnimation {
                    id: yAnim
                    target: animationSeed
                    property: "y"
                    duration: 1000
                }
                PropertyAnimation {
                    id: sizeAnim
                    target: animationSeed
                    property: "width"
                    duration: 1000
                }

                onStopped: {
                    animationSeed.visible = false
                    animationSeed.toPit.seeds = animationSeed.toPit.seeds + 1
                    Activity.redistribute()
                }
            }
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home }
            onHelpClicked: {
                displayDialog(dialogHelp)
            }
            onHomeClicked: activity.home()
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(() => {})
        }
    }

}
