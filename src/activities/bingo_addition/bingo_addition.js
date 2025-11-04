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
    items.indexCellList = randRange(0, cellsList.length - 1)
    // items.cellModel.setProperty(items.indexCellList, "found_", true)

    var number = items.cellModel.get(cellsList[items.indexCellList]).value_
    switch(items.mode) {
    case 0:
        buildAddition(number)
        break
    case 1:
        buildSubtraction(number)
        break
    case 2:
        buildMultiplication(number)
        break
    case 3:
        buildDivision(number)
        break
    }
}

function checkAnswer(idx, value) {
    var number = items.cellModel.get(cellsList[items.indexCellList]).value_
    if (number === value)
        items.cellModel.setProperty(idx, "found_", true)
    else
        items.cellModel.setProperty(idx, "failed_", true)

    const index = cellsList.indexOf(idx)
    if (index > -1) {
      cellsList.splice(index, 1)
    }

    // cellsList.splice(idx, 1)
    console.log(idx, cellsList)
    askQuestion()
}

function buildAddition(num) {
    var remainder = randRange(1, num - 1)
    items.theQuestion = `${remainder} + ${num - remainder} = ?` // ${num}`
}

function buildSubtraction(num) {
    var remainder = randRange(num + 1, num + 10)
    items.theQuestion = `${remainder + num} - ${remainder} = ?` // ${num}`
}

function buildMultiplication(num) {
    var factors = Core.shuffle(primeFactorization(num))
    var spliceIndex = randRange(1, factors.length - 1)
    var firsts = factors.splice(1, spliceIndex)     // Split factors in two groups
    // console.log(firsts, factors)
    if (firsts.length < 1)                          // firsts can't be empty
        firsts = [ 1 ]
    var multiplier = 1
    var multiplicand = 1
    while (firsts.length)                           // Multiply all elements of firsts
        multiplier *= firsts.pop()
    while (factors.length)                          // Multiply all elements of factors
        multiplicand *= factors.pop()
    items.theQuestion = `${multiplier} × ${multiplicand} = ?`   // ${num}`
}

function buildDivision(num) {
    var multiplier = randRange(1, 9)
    items.theQuestion = `${multiplier * num} ÷ ${multiplier} = ?` // ${num}`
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

function initMultiplication() {
    for (var i = 0; i < 25; i++) {
        items.cellModel.append(
                    {   value_: randRange(1, 9) * randRange(1, 9),
                        found_: false,
                        failed_: false
                    })
        cellsList.push(i)
    }
}

function initDivision() {
    for (var i = 0; i < 25; i++) {
        items.cellModel.append(
                    {   value_: randRange(1, 9),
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
    case 2:
        initMultiplication()
        break
    case 3:
        initDivision()
        break
    }
}

function primeFactorization(n) {
    if (n < 2) return []

    const factors = []
    let divisor = 2

    while (divisor * divisor <= n) {
        if (n % divisor === 0) {
            factors.push(divisor)
            n /= divisor
        } else {
            divisor++
        }
    }

    if (n > 1) {
        factors.push(n)
    }

    return factors
}
