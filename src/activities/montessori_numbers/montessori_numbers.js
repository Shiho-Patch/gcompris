/* GCompris - montessori_numbers.js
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
    initLevel()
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
    items.tokenDisplay.tbar.value = unit
    items.tokenDisplay.ttab.value = ten
    items.tokenDisplay.tcub.value = hundred
//    items.cggoal.text = goal      // for debugging purpose
}

function checkresult(index, value) {
    var ok = ( items.tokenDisplay.tbar.value === items.resultBoard.getValue(0))
    if (items.levels[currentLevel].digits > 1) {
        ok &= ( items.tokenDisplay.ttab.value === items.resultBoard.getValue(1))
    }
    if (items.levels[currentLevel].digits > 2) {
        ok &= ( items.tokenDisplay.tcub.value === items.resultBoard.getValue(2))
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

function refreshLevel() {
}

function initLevel() {
    items.audioVoices.clearQueue()
    items.bar.level = currentLevel + 1
    items.resultBoard.clearBoard()
//    items.mainBase = items.levels[currentLevel].base
    items.nbDigits = items.levels[currentLevel].digits
    items.tokenDisplay.digits = items.nbDigits
    items.resultBoard.digits = items.nbDigits
    items.selectedItem = -1
    items.rangeMin = items.levels[currentLevel].rangeMin
    items.rangeMax = items.levels[currentLevel].rangeMax
    newGoal()
//    console.log("Goal : " + goal)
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

