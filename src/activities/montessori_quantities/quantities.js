/* GCompris - quantities.js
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

var goods       = [ "flower", "lion", "tux", "smiley", "gnu", "star", "sun", "panda"]
var colorodd    = "#f0d578"
var coloreven   = "#d4a418"
var colorborder = "#b98a1c"
var locale      = ""

var tokenSize   = 26
var goalInt     = 0                     // Goal, integer value
var goalArray   = [ 0, 0, 0 ]           // Goal, string encoded in current base (hundreds, tens, units)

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
    goalInt = Math.floor(Math.random() * (items.mainbase * items.mainbase * items.mainbase))
    var unit    = goalInt % items.mainbase
    var ten     = ((goalInt - unit) / items.mainbase) % items.mainbase
    var hundred = ((goalInt - (items.mainbase * ten) - unit) / (items.mainbase * items.mainbase)) % items.mainbase
    goalArray = [hundred, ten, unit]
    items.goalBoard.card1.value = hundred
    items.goalBoard.card2.value = ten
    items.goalBoard.card3.value = unit
//    console.log("Goalstr : " + goalEnbased)
}

function checkresult() {
//    playLetter(proposal[index])
    if (    (goalArray[0] === items.dropBoard.tcub.value) &&
            (goalArray[1] === items.dropBoard.ttab.value) &&
            (goalArray[2] === items.dropBoard.tbar.value)
    ) {
        items.endtimer.start()              // timer wait for message display and voice terminate before congratulations
    }
}

function congratulations() {
//    items.audioVoices.append(GCompris.ApplicationInfo.getAudioFilePath("voices-$CA/"+locale+"/alphabet/"
//                            + Core.getSoundFilenamForChar(enbased)))
//    items.message.visible = false
    items.bonus.good(goods[Math.floor(Math.random() * goods.length)])   // random congratulation picture and next level
}

function playLetter(letter) {
    items.audioVoices.append(GCompris.ApplicationInfo.getAudioFilePath("voices-$CA/"+locale+"/alphabet/"
                            + Core.getSoundFilenamForChar(letter)))
}

function initLevel() {
//    items.audioVoices.clearQueue()
    items.bar.level = currentLevel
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

