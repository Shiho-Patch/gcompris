/* GCompris - Numbers.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "montessori_numbers.js" as Activity

ActivityBase {
    id: activity

    onStart: focus = true
    onStop: {}

    pageComponent: Image {
        id: background
        source: "qrc:/gcompris/src/activities/mosaic/resource/background.svg"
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
            property Item activityPage: activity
            property alias background: background
            property alias bar: bar
            property alias bonus: bonus
            property alias mainBase: mainArea.mainBase
            property alias displayTokens: displayTokens
            property alias resultBoard: resultBoard
            property alias cardsBoard: cardsBoard
            property alias score: score
            property alias locale: background.locale
            property var levels: activity.datasetLoader.data
            property int currentSubLevel: 0
            property int nbSubLevel
            property int nbDigits
            property int selectedItem
            property int rangeMin
            property int rangeMax
            property GCAudio audioVoices: activity.audioVoices
        }

        onStart: { Activity.start(items) }
        onStop: { Activity.stop() }

        // Tutorial section
        Image {
            id: tutorialImage
            source: "qrc:/gcompris/src/activities/guesscount/resource/backgroundW01.svg"
            anchors.fill: parent
            visible: true
            z: 5
            Tutorial {
                id: tutorialSection
                useImage: false
                tutorialDetails: Activity.tutorialInstructions
                onSkipPressed: {
                    Activity.initLevel()
                    tutorialImage.visible = false
                }
            }
        }

        Rectangle {
            id: mainArea
            property int tokenSize: Math.min(background.width / 30, background.height / 30)
            property int mainBase: 10
            anchors.top: parent.top
            anchors.bottom: bar.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: displayTokens.width
            anchors.margins: 5
            anchors.topMargin: 2 * tokenSize
            color: "transparent"
            Column {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                DisplayTokens { id: displayTokens }
                ResultBoard { id: resultBoard  }
                CardsBoard{ id: cardsBoard   }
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
            anchors.top: mainArea.top
            anchors.right: mainArea.right
            sourceSize.width: width
            onClicked: Activity.checkResult()
            mouseArea.enabled: !bonus.isPlaying
        }

        Score {
            id: score
            numberOfSubLevels: items.nbSubLevel
            currentSubLevel: items.currentSubLevel
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: undefined
            anchors.bottom: undefined
            visible: !tutorialImage.visible
            scale: 0.6
        }

        Bonus {
            id: bonus
            Component.onCompleted: win.connect(Activity.nextLevel)
        }
    }
}
