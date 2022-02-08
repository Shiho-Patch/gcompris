/* GCompris - LettersOrdering.js
*
* Copyright (C) 2020 Bruno ANSELME <be.root@free.fr>
*
* Authors:
*   Bastiaan Verhoef <b.f.verhoef@student.utwente.nl> (GTK+ version)
*   Stephane Mankowski <stephane@mankowski.fr> (Qt Quick port)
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

var url = "qrc:/gcompris/src/activities/LettersOrdering/resource/"
var resUrl = "qrc:/gcompris/src/activities/braille_fun/resource/"
var currentLevel = 0
var items
var goods = [ "flower", "lion", "tux", "smiley", "gnu", "star", "sun", "panda"]

var strings = [ qsTr("a big hat"),
                qsTr("a nice flower"),
                qsTr("a new bike"),
                qsTr("the beautiful boat"),
                qsTr("the little car"),
                qsTr("colored balloons"),
                qsTr("a yellow bus"),
                qsTr("a golden parachute"),
                qsTr("the little mermaid")
        ]
var numberOfLevel = strings.length

function start(items_) {
    items = items_
    var maxlength = 0
    for (var i = 0; i < numberOfLevel; i++) {
        maxlength = (strings[i].length > maxlength) ? strings[i].length : maxlength
    }
    items.lettersboard.maxStringLength = maxlength
    currentLevel = 0
    initLevel()
}

function stop() {
}

function checkresult() {
    if (items.smodel.model2string() === strings[currentLevel]) {
        items.bonus.good(goods[Math.floor(Math.random() * goods.length)])   // random congratulation picture and next level
    }
}

function initLevel() {
    items.bar.level = currentLevel + 1
    items.maintext.text= strings[currentLevel]
    items.smodel.clear();
    for (var i = 0; i < items.maintext.text.length; i++) {
        items.smodel.append({
            "letter" : items.maintext.text[i],
        });
    }
    items.smodel.shuffleModel()
    items.smodel.pushSpaces()
    items.maintext.visible = true
    items.lettersboard.forceActiveFocus()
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
