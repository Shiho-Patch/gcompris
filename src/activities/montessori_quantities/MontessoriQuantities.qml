/* GCompris - Quantities.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   This program is free software; you can redistribute it and/or modify
 *   it under the terms of the GNU General Public License as published by
 *   the Free Software Foundation; either version 3 of the License, or
 *   (at your option) any later version.
 *
 *   This program is distributed in the hope that it will be useful,
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *   GNU General Public License for more details.
 *
 *   You should have received a copy of the GNU General Public License
 *   along with this program; if not, see <https://www.gnu.org/licenses/>.
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "montessori_quantities.js" as Activity
import "qrc:/gcompris/src/core/core.js" as Core

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        source: "qrc:/gcompris/src/activities/align4-2players/resource/" + "background.svg"
        sourceSize.width: width
        sourceSize.height: height
        fillMode: Image.PreserveAspectCrop
        anchors.fill: parent
        signal start
        signal stop

        // system locale by default
        property string locale: "system"

        Component.onCompleted: {
            dialogActivityConfig.initialize()
            activity.start.connect(start)
            activity.stop.connect(stop)
        }

        // Add here the QML items you need to access in javascript
        QtObject {
            id: items
            property Item  activityPage: activity
            property alias background: background
            property alias bar: bar
            property alias bonus: bonus
            property alias tokenSize: mainArea.tokenSize
            property alias mainbase: mainArea.mainbase
            property alias goalBoard: goalBoard
            property alias dropBoard: dropBoard
            property alias tokenBoard: tokenBoard
            property alias locale: background.locale
            property var   levels: activity.datasetLoader.data
            property int   selectedDigit
            property GCAudio audioVoices: activity.audioVoices
        }

        onStart: { Activity.start(items) }
        onStop:  { Activity.stop() }

//        GCText {
//            id: cgtitle
//            anchors.top: parent.top
//            anchors.horizontalCenter: parent.horizontalCenter
//            text: "Montessori quantities"
//            fontSize: tinySize
//            visible: true
//        }

        GCText {
            id: txtBase
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 5
            text: "Base " + mainArea.mainbase
            fontSize: tinySize
            visible: true
        }

        Rectangle {
            id: mainArea
            property int tokenSize: Math.min(mainArea.width / 30, mainArea.height / 30)
            property int mainbase: 10
//            anchors.top: cgtitle.bottom
            anchors.top: parent.top
            anchors.bottom: bar.top
            anchors.left: background.left
            anchors.right: background.right
            anchors.margins: 5
            color: "transparent"

            // Remove element when dragging out from cub, tab and bar
            DropArea {
                id: backDrop
                anchors.fill: parent
                keys: [ "dropcub", "droptab", "dropBar" ]
                onDropped: {
                    if (drop.source.parent.parent === dropBoard.tcub)
                        dropBoard.tcub.value--
                    else if (drop.source.parent.parent === dropBoard.ttab)
                        dropBoard.ttab.value--
                    else if (drop.source.parent.parent === dropBoard.tbar)
                        dropBoard.tbar.value--
                }
            }

            Column {
                anchors.top: parent.top
                anchors.left: mainArea.left
                anchors.right: mainArea.right
                spacing: 5
                GoalBoard   { id: goalBoard }
                DropBoard   { id: dropBoard; z: 2 }
                TokenBoard  { id: tokenBoard }
            }
        }

        DialogChooseLevel {
            id: dialogActivityConfig
            currentActivity: activity.activityInfo

            onSaveData: {
                levelFolder = dialogActivityConfig.chosenLevels
                currentActivity.currentLevels = dialogActivityConfig.chosenLevels
                ApplicationSettings.setCurrentLevels(currentActivity.name, dialogActivityConfig.chosenLevels)
                // restart activity on saving
                background.start()
            }
            onClose: {
                home()
            }
            onStartActivity: {
                background.start()
            }
        }

        DialogHelp {
            id: dialogHelp
            onClose: home()
        }

        Bar {
            id: bar
            content: BarEnumContent { value: help | home | level | activityConfig }
            onHelpClicked: displayDialog(dialogHelp)
            onActivityConfigClicked: displayDialog(dialogActivityConfig)
            onPreviousLevelClicked: Activity.previousLevel()
            onNextLevelClicked: Activity.nextLevel()
            onHomeClicked: activity.home()
        }

        BarButton {
            id: okButton
            source: "qrc:/gcompris/src/core/resource/bar_ok.svg"
            width: 60 * ApplicationInfo.ratio
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 10
            sourceSize.width: width
            onClicked: Activity.checkResult()
            mouseArea.enabled: !bonus.isPlaying
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(Activity.nextLevel)
        }

        Keys.onPressed: {
            if (event.key === Qt.Key_PageDown) {
                mainArea.mainbase--;
                if (mainArea.mainbase < 2) { mainArea.mainbase = 2 }
                txtBase.text = "Base " + mainArea.mainbase
                Activity.initLevel();
                event.accepted = true;
            }
            if (event.key === Qt.Key_PageUp) {
                mainArea.mainbase++;
                if (mainArea.mainbase > 10) { mainArea.mainbase = 10 }
                txtBase.text = "Base " + mainArea.mainbase
                Activity.initLevel();
                event.accepted = true;
            }
        }
    }
}
