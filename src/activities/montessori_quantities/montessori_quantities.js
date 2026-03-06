/* GCompris - montessori_quantities.js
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

var url             = "qrc:/gcompris/src/activities/montessori_numbers/"
var currentLevel    = 0
var numberOfLevel   = 10
var items

var colorOdd = "#f0d578"
var colorEven = "#d4a418"
var colorBorder = "#855d00"
//var colorHover = "#dcc36f"
//var colorHover = "#bca34f"
var colorHover = "#55555555"
var boardColor = "#88888888"
var locale = ""

var goal = 0                     // Goal, integer value (base 10)
var goalArray = [ 0, 0, 0 ]           // Goal, encoded in current base (hundreds, tens, units)

function start(items_) {
    items = items_
    // register the voices for the locale
    locale = GCompris.ApplicationInfo.getVoicesLocale(items.locale)
    GCompris.DownloadManager.updateResource(GCompris.DownloadManager.getVoicesResourceForLocale(locale));
    currentLevel = 0
    nextLevel()
    numberOfLevel = items.levels.length
}

function stop() { }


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
    goalArray = [hundred, ten, unit]
    items.goalBoard.card1.value = hundred
    items.goalBoard.card2.value = ten
    items.goalBoard.card3.value = unit
}

function checkResult() {
    if (    (goalArray[0] === items.dropBoard.tokCub.value) &&
            (goalArray[1] === items.dropBoard.tokTab.value) &&
            (goalArray[2] === items.dropBoard.tokBar.value)
    ) {
        items.bonus.good("smiley")
    } else {
        items.bonus.bad("smiley")
    }
}

function initLevel() {
    items.audioVoices.clearQueue()
    numberOfLevel = items.levels.length
    items.bar.level = currentLevel
    items.nbDigits = items.levels[currentLevel].digits
    items.dropBoard.digits = items.nbDigits
    items.tokenBoard.digits = items.nbDigits
    items.rangeMin = items.levels[currentLevel].rangeMin
    items.rangeMax = items.levels[currentLevel].rangeMax
    items.showNumbers = items.levels[currentLevel].showNumbers
    newGoal()
    items.dropBoard.tokBar.value = 0
    items.dropBoard.tokTab.value = 0
    items.dropBoard.tokCub.value = 0
}

function nextLevel() {
    if(numberOfLevel <= ++currentLevel ) {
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
