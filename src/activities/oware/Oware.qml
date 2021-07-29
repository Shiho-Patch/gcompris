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
            property alias pitListModel1: pitListModel1
            property alias pitListModel2: pitListModel2
            property int hand1count
            property int hand2count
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
            }

            ListModel {
                id: pitListModel1
            }

            ListModel {
                id: pitListModel2
            }

            Board {
                id: board
                anchors {
                    horizontalCenter: layoutArea.horizontalCenter
                    verticalCenter: layoutArea.verticalCenter
                }
                width: Math.min(layoutArea.width / 7, layoutArea.height / 5) * 6
            }
            
            ScoreItem {
                id: player1score
                player: 1
                height: Math.min(layoutArea.height/7, Math.min(layoutArea.width/7, bar.height * 1.05))
                width: height*11/8
                anchors {
                    top: layoutArea.top
                    topMargin: 5
                    left: layoutArea.left
                    leftMargin: 5
                }
                playerImageSource: Activity.url + "player_1.svg"
                backgroundImageSource: Activity.url + "score_1.svg"
            }

            ScoreItem {
                id: player2score
                player: 2
                height: Math.min(layoutArea.height/7, Math.min(layoutArea.width/7, bar.height * 1.05))
                width: height*11/8
                anchors {
                    top: layoutArea.top
                    topMargin: 5
                    right: layoutArea.right
                    rightMargin: 5
                }
                playerImageSource: Activity.url + "player_2.svg"
                backgroundImageSource: Activity.url + "score_2.svg"
                playerScaleOriginX: player2score.width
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
