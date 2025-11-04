/* GCompris - bingo_addition.js
 *
 * SPDX-FileCopyrightText: 2025 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library
.import QtQuick as Quick
.import "qrc:/gcompris/src/core/core.js" as Core

var numberOfLevel = 4
var items
var cellsList = []  // Array of not found indexes in cellModel

function start(items_) {
    items = items_;
    // Make sure numberOfLevel is initialized before calling Core.getInitialLevel
    items.currentLevel = Core.getInitialLevel(numberOfLevel)
    initLevel();
}

function stop() {
}

function initLevel() {
    initGrid()
    askQuestion()
}

function nextLevel() {
    items.currentLevel = Core.getNextLevel(items.currentLevel, numberOfLevel);
    initLevel();
}

function previousLevel() {
    items.currentLevel = Core.getPreviousLevel(items.currentLevel, numberOfLevel);
    initLevel();
}

// returns a number between min and max inclusive
function randRange(min, max) { return min + Math.floor(Math.random() * (max - min + 1)) }

function askQuestion() {
    items.currentCell = randRange(0, cellsList.length - 1)
    items.cellModel.setProperty(items.currentCell, "found_", true)

    var number = items.cellModel.get(items.currentCell).value_
    switch(items.mode) {
    case 0:
        buildAddition(number)
        break
    case 1:
        buildSubtraction(number)
        break
    }
}

function buildAddition(num) {
    var remainder = randRange(1, num - 1)
    items.theQuestion = `${remainder} + ${num - remainder} = ?` // ${num}`
}

function buildSubtraction(num) {
    var remainder = randRange(num + 1, num + 10)
    items.theQuestion = `${remainder + num} - ${remainder} = ?` // ${num}`
}

function initSubtraction() {
    for (var i = 0; i < 25; i++) {
        items.cellModel.append(
                    {   value_: randRange(1, 9),
                        found_: false,
                        failed_: false
                    })
        cellsList.push(i)
    }
}

function initAddition() {
    for (var i = 0; i < 25; i++) {
        items.cellModel.append(
                    {   value_: randRange(2, 18),
                        found_: false,
                        failed_: false
                    })
        cellsList.push(i)
    }
}

function initGrid() {
    cellsList = []
    items.cellModel.clear()
    switch(items.mode) {
    case 0:
        initAddition()
        break
    case 1:
        initSubtraction()
        break
    }
}
