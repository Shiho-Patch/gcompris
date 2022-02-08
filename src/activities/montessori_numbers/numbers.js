/* GCompris - numbers.js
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
var numberOfLevel   = 1
var items

var goods       = [ "flower", "lion", "tux", "smiley", "gnu", "star", "sun", "panda"]
var colorodd    = "#f0d578"
var coloreven   = "#d4a418"
var colorborder = "#b98a1c"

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
}

function stop() {
}

function newGoal() {
    goal = Math.floor(Math.random() * (items.mainbase * items.mainbase * items.mainbase))
    var unit    = goal % items.mainbase
    var ten     = ((goal - unit) / items.mainbase) % items.mainbase
    var hundred = ((goal - (items.mainbase * ten) - unit) / (items.mainbase * items.mainbase)) % items.mainbase
    items.tokenDisplay.tbar.value = unit
    items.tokenDisplay.ttab.value = ten
    items.tokenDisplay.tcub.value = hundred
}

function checkresult(index, value) {
    if (    ( items.tokenDisplay.tbar.value === items.resultBoard.getValue(0)) &&
            ( items.tokenDisplay.ttab.value === items.resultBoard.getValue(1)) &&
            ( items.tokenDisplay.tcub.value === items.resultBoard.getValue(2))) {
        items.endtimer.start()              // timer wait for message display and voice terminate before congratulations
    }
}

function congratulations() {
    items.bonus.good(goods[Math.floor(Math.random() * goods.length)])   // random congratulation picture and next level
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

