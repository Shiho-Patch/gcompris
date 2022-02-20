/* GCompris - montessori_quantities.js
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

var url             = "qrc:/gcompris/src/activities/montessori_numbers/"
var currentLevel    = 0
var numberOfLevel   = 10
var items

var colorOdd    = "#f0d578"
var colorEven   = "#d4a418"
var colorBorder = "#855d00"
//var colorHover  = "#dcc36f"
//var colorHover  = "#bca34f"
var colorHover  = "#55555555"
var boardColor  = "#88888888"
var locale      = ""

var goalInt     = 0                     // Goal, integer value (base 10)
var goalArray   = [ 0, 0, 0 ]           // Goal, encoded in current base (hundreds, tens, units)

function start(items_) {
    items = items_
    // register the voices for the locale
    locale = GCompris.ApplicationInfo.getVoicesLocale(items.locale)
    GCompris.DownloadManager.updateResource(GCompris.DownloadManager.getVoicesResourceForLocale(locale));
    currentLevel = 0
    initLevel()
}

function stop() { }

function newGoal() {
    goalInt = Math.floor(Math.random() * (items.mainbase * items.mainbase * items.mainbase))
    var unit    = goalInt % items.mainbase
    var ten     = ((goalInt - unit) / items.mainbase) % items.mainbase
    var hundred = ((goalInt - (items.mainbase * ten) - unit) / (items.mainbase * items.mainbase)) % items.mainbase
    goalArray = [hundred, ten, unit]
    items.goalBoard.card1.value = hundred
    items.goalBoard.card2.value = ten
    items.goalBoard.card3.value = unit
}

function checkResult() {
    if (    (goalArray[0] === items.dropBoard.tcub.value) &&
            (goalArray[1] === items.dropBoard.ttab.value) &&
            (goalArray[2] === items.dropBoard.tbar.value)
    ) {
        items.bonus.good("smiley")
    } else {
        items.bonus.bad("smiley")
    }
}

function initLevel() {
    items.audioVoices.clearQueue()
    items.bar.level = currentLevel
    items.tokenBoard.switchDigit(-1)
    newGoal()
    items.dropBoard.tbar.value = 0
    items.dropBoard.ttab.value = 0
    items.dropBoard.tcub.value = 0
}

function nextLevel() {
    if(numberOfLevel < ++currentLevel) {
        currentLevel = 1
    }
    initLevel();
}

function previousLevel() {
    if(--currentLevel < 1) {
        currentLevel = numberOfLevel
    }
    initLevel();
}
