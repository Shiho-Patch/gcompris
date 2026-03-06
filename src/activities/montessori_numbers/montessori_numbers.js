/* GCompris - montessori_numbers.js
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
.pragma library
.import QtQuick 2.9 as Quick
.import GCompris 1.0 as GCompris //for ApplicationInfo
.import "qrc:/gcompris/src/core/core.js" as Core

var url = "qrc:/gcompris/src/activities/montessori_numbers/resource/"
var currentLevel = 0
var numberOfLevel
var goalsArray
var items

var colorOdd = "#f0d578"
var colorEven = "#d4a418"
var colorBorder = "#855d00"
var colorHover = "#dcc36f"

var cardCount = 3                   // Between 1 and 3
var goal = 0                        // Goal, integer value
var locale = ""

var tutorialInstructions = [
            {
                "instruction": qsTr("Find the numbers of tokens displayed. Click on a card number, click again in an empty card above.")                ,
                "instructionQml": ""
            }
        ];

function start(items_) {
    items = items_
    // register the voices for the locale
    locale = GCompris.ApplicationInfo.getVoicesLocale(items.locale)
    GCompris.DownloadManager.updateResource(GCompris.DownloadManager.getVoicesResourceForLocale(locale));
    numberOfLevel = items.levels.length
    currentLevel = 0
    items.currentSubLevel = 0
    initLevel()
}

function stop() {
}

function getRangeInt(min, max) {
    return min + Math.floor(Math.random() * (max - min));
}
function newGoal() {
    items.resultBoard.clearBoard()
    goal = goalsArray[items.currentSubLevel]
    var unit = 0
    if (items.nbDigits === 1) {       // Special case for first level, range 1 to 10
        unit = goal
    } else {
        unit = goal % items.mainBase
    }
    var ten     = ((goal - unit) / items.mainBase) % items.mainBase
    var hundred = ((goal - (items.mainBase * ten) - unit) / (items.mainBase * items.mainBase)) % items.mainBase
    items.displayTokens.tokBar.value = unit
    items.displayTokens.tokTab.value = ten
    items.displayTokens.tokCub.value = hundred
}

function rangeArray(start, end) {                                   // fill array with incremental values
  return Array(end - start + 1).fill().map((_, idx) => start + idx)
}

function initGoals() {
    goalsArray = []
    var tmpArray = []
    var n
    if (items.rangeMax - items.rangeMin + 1 === items.nbSubLevel) { // Complete set of data (min to max)
        for (n = items.rangeMin; n <= items.rangeMax; n++) {        // Fill tmpArray with all values
            tmpArray.push(n)
        }
        if (!items.levels[currentLevel].ordered) {                  // shuffle elements if needed
            while (tmpArray.length > 0) {
                goalsArray.push(tmpArray.splice(Math.floor(Math.random() * tmpArray.length), 1)[0])     // Take first element of returned array
            }
        } else {
            goalsArray = tmpArray.splice(0,tmpArray.length)         // ordered elements
        }
    } else {                                                        // random nbSubLevel elements, no order
        tmpArray = rangeArray(items.rangeMin, items.rangeMax )      // fill a range wide array of values
        for (n = 0; n < items.nbSubLevel; n++) {                    // Extract at random indexes to avoid duplicates
            goalsArray.push(tmpArray.splice(Math.floor(Math.random() * tmpArray.length), 1)[0])
        }
    }
}

function checkResult(index, value) {
    var card1 = items.resultBoard.getValue(1)
    var card2 = items.resultBoard.getValue(2)
    items.selectedItem = -1     // stops swinging card
    // handles the first empty cards as zeros
    if ((items.levels[currentLevel].digits === 3) && (card2 === -1)) card2 = 0
    if ((items.levels[currentLevel].digits === 2) && (card1 === -1)) card1 = 0
    var ok = (items.displayTokens.tokBar.value === items.resultBoard.getValue(0))
    if (items.levels[currentLevel].digits > 1) {
        ok &= (items.displayTokens.tokTab.value === card1)
    }
    if (items.levels[currentLevel].digits > 2) {
        ok &= (items.displayTokens.tokCub.value === card2)
    }
    if (ok) {
        items.audioVoices.play("qrc:/gcompris/src/core/resource/sounds/win.wav");
        ++items.currentSubLevel;
        items.score.playWinAnimation();
        if(items.currentSubLevel === items.nbSubLevel) {
            items.bonus.good("sun")
        } else {
            newGoal()
        }
    } else {
        items.bonus.bad("sun")
    }

}

function playLetter(letter) {
    items.audioVoices.append(GCompris.ApplicationInfo.getAudioFilePath("voices-$CA/"+locale+"/alphabet/"
                            + Core.getSoundFilenamForChar(letter)))
}

function initLevel() {
    items.bar.level = currentLevel + 1
    items.nbDigits = items.levels[currentLevel].digits
    items.displayTokens.digits = items.nbDigits
    items.resultBoard.digits = items.nbDigits
    items.selectedItem = -1
    items.rangeMin = items.levels[currentLevel].rangeMin
    items.rangeMax = items.levels[currentLevel].rangeMax
    items.nbSubLevel = items.levels[currentLevel].subLevels
    items.currentSubLevel = 0
    initGoals()
    newGoal()
    console.log(JSON.stringify(goalsArray))     // for debug
    newGoal()
}

function nextLevel() {
    if(numberOfLevel <= ++currentLevel) {
        currentLevel = 0
    }
    initLevel();
}

function previousLevel() {
    if(--currentLevel < 0) {
        currentLevel = numberOfLevel - 1
    }
    initLevel();
}

