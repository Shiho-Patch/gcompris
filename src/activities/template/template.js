/* GCompris - template.js
 *
 * SPDX-FileCopyrightText: YEAR NAME <EMAIL>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library
.import QtQuick 2.12 as Quick
.import GCompris 1.0 as GCompris //for ApplicationInfoTree

var numberOfLevel = 4
var items

function start(items_) {
    items = items_;
    if(GCompris.ActivityInfoTree.startingLevel < numberOfLevel) {
        items.currentLevel = GCompris.ActivityInfoTree.startingLevel;
    }
    initLevel();
}

function stop() {
}

function initLevel() {
}

function nextLevel() {
    if(numberOfLevel <= ++items.currentLevel) {
        items.currentLevel = 0;
    }
    initLevel();
}

function previousLevel() {
    if(--items.currentLevel < 0) {
        items.currentLevel = numberOfLevel - 1;
    }
    initLevel();
}
