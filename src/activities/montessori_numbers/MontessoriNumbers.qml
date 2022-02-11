/* GCompris - Numbers.qml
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
import "montessori_numbers.js" as Activity
import "qrc:/gcompris/src/core/core.js" as Core

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        source: "qrc:/gcompris/src/activities/mosaic/resource/" + "background.svg"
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

        onWidthChanged:  Activity.refreshLevel()
        onHeightChanged: Activity.refreshLevel()

        // Add here the QML items you need to access in javascript
        QtObject {
            id: items
            property Item   activityPage: activity
            property alias  background: background
            property alias  bar: bar
            property alias  bonus: bonus
            property alias  tokenSize: mainArea.tokenSize
            property alias  mainbase: mainArea.mainbase
            property alias  tokenDisplay: tokenDisplay
            property alias  resultBoard: resultBoard
            property alias  cardsBoard: cardsBoard
            property alias  locale: background.locale
            property alias  endtimer: endtimer
            property var    levels: activity.datasetLoader.data
            property GCAudio audioVoices: activity.audioVoices
        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        Timer {
            id: endtimer
            interval: 1000
            running: false
            repeat: false
            onTriggered: Activity.congratulations()
            triggeredOnStart: false
        }

        GCText {
            id: cgtitle
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            text: qsTr("Montessori numbers")
            fontSize: smallSize
            visible: true
        }

        GCText {
            id: txtbase
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: 5
            text: "Base " + items.mainbase
            fontSize: tinySize
            visible: true
        }

        Rectangle {
            id: mainArea
            property int tokenSize: Math.min(background.width / 40, background.height / 30)
            property int mainbase: 10
            anchors.top: cgtitle.bottom
//            anchors.top: parent.top
            anchors.bottom: bar.top
            anchors.left: background.left
            anchors.right: background.right
            anchors.margins: 5
            anchors.topMargin: 2 * tokenSize
            color: "transparent"
            Column {
                anchors.top: parent.top
                anchors.left: mainArea.left
                anchors.right: mainArea.right
                spacing: 10
                TokenDisplayNumbers    { id: tokenDisplay }
                ResultBoard     { id: resultBoard  }
                CardsBoard      { id: cardsBoard   }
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
            content: BarEnumContent { value: help | home | level | activityConfig}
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
            onClicked: Activity.checkresult()
            mouseArea.enabled: !bonus.isPlaying
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(Activity.nextLevel)
        }

        Keys.onPressed: {
            if (event.key === Qt.Key_PageDown) {
                items.mainbase--;
                if (items.mainbase < 2) { items.mainbase = 2 }
                txtbase.text =qsTr("Base") + " " + items.mainbase
                Activity.initLevel();
                event.accepted = true;
            }
            if (event.key === Qt.Key_PageUp) {
                items.mainbase++;
                if (items.mainbase > 10) { items.mainbase = 10 }
                txtbase.text = qsTr("Base") + " " + items.mainbase
                Activity.initLevel();
                event.accepted = true;
            }
        }
    }
}
