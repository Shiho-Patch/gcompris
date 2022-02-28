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

var url             = "qrc:/gcompris/src/activities/montessori_numbers/resource/"
var currentLevel    = 0
var numberOfLevel
var items

var colorOdd    = "#f0d578"
var colorEven   = "#d4a418"
var colorBorder = "#855d00"
var colorHover = "#dcc36f"

var cardCount   = 3                     // Between 1 and 3
var goal        = 0                     // Goal, integer value
var locale      = ""

function start(items_) {
    items = items_
    // register the voices for the locale
    locale = GCompris.ApplicationInfo.getVoicesLocale(items.locale)
    GCompris.DownloadManager.updateResource(GCompris.DownloadManager.getVoicesResourceForLocale(locale));
    currentLevel = 0
    nextLevel()
    numberOfLevel = items.levels.length
}

function stop() {
}

function getRangeInt(min, max) {
    return min + Math.floor(Math.random() * (max - min));
}
function newGoal() {
    goal = getRangeInt(items.rangeMin, items.rangeMax + 1)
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
//    items.goalText.text = goal      // for debugging purpose
}

function checkResult(index, value) {
    var card1 = items.resultBoard.getValue(1)
    var card2 = items.resultBoard.getValue(2)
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
        items.bonus.good("sun")
    } else {
        items.bonus.bad("sun")
    }

}

function playLetter(letter) {
    items.audioVoices.append(GCompris.ApplicationInfo.getAudioFilePath("voices-$CA/"+locale+"/alphabet/"
                            + Core.getSoundFilenamForChar(letter)))
}

function initLevel() {
    items.audioVoices.clearQueue()
    items.bar.level = currentLevel + 1
    items.resultBoard.clearBoard()
    items.nbDigits = items.levels[currentLevel].digits
    items.displayTokens.digits = items.nbDigits
    items.resultBoard.digits = items.nbDigits
    items.selectedItem = -1
    items.rangeMin = items.levels[currentLevel].rangeMin
    items.rangeMax = items.levels[currentLevel].rangeMax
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

