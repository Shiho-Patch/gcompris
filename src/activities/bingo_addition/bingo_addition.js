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
var cellsList = []  // Array of not found nor failed indexes in cellModel

function start(items_) {
    items = items_;
    // Make sure numberOfLevel is initialized before calling Core.getInitialLevel
    numberOfLevel = items.levels.length
    items.currentLevel = Core.getInitialLevel(numberOfLevel)
    initLevel();
}

function stop() {
}

function initLevel() {
    items.progressTimer.stop()
    items.board.enabled = true
    items.animationRunning = false
    items.board.opacity = 1.0
    items.cellModel.clear()
    items.boardSize = items.levels[items.currentLevel].boardSize
    items.subLevelCount = items.levels[items.currentLevel].nbSubLevel
    items.duration = items.levels[items.currentLevel].duration
    initGrid()
}

function nextLevel() {
    items.currentSubLevel = 0
    items.currentLevel = Core.getNextLevel(items.currentLevel, numberOfLevel);
    initLevel();
}

function previousLevel() {
    items.currentLevel = Core.getPreviousLevel(items.currentLevel, numberOfLevel);
    initLevel();
}

function nextSubLevel() {
    items.currentSubLevel++
    if (items.currentSubLevel >= items.levels[items.currentLevel].nbSubLevel) {
        items.bonus.good("flower")
    } else {
        initLevel()
    }
}

// returns a number between min and max inclusive
function randRange(min, max) { return min + Math.floor(Math.random() * (max - min + 1)) }

function askQuestion() {
    items.indexCellList = randRange(0, cellsList.length - 1)    // choose an index in the remaining not found cells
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
    items.progressBar.value = 0
    items.progressTimer.restart()
}

function checkCompleted() {
    var completed = false
    var impossible = false
    var diag1Dead = false
    var diag2Dead = false
    var diag1OK = true
    var diag2OK = true
    var deadRowCount = 0
    var deadColCount = 0
    // check if a row or a column is completed
    for (var row = 0; row < items.boardSize; row++) {
        var rowDead = false     // a row is dead if one cell failed
        var colDead = false     // a column is dead if one cell failed
        var rowOK = true
        var colOK = true

        for (var col = 0; col < items.boardSize; col++) {   // check rows and columns together
            rowOK = rowOK && items.cellModel.get(row * items.boardSize + col).found_        // check rows
            colOK = colOK && items.cellModel.get(col * items.boardSize + row).found_        // check columns
            rowDead = rowDead || items.cellModel.get(row * items.boardSize + col).failed_
            colDead = colDead || items.cellModel.get(col * items.boardSize + row).failed_
        }
        if (rowDead) deadRowCount++
        if (colDead) deadColCount++
        // if a row or a column is completed, flash the numbers
        for (col = 0; col < items.boardSize; col++) {
            if (rowOK)
                items.cellModel.setProperty(row * items.boardSize + col, "flash_", true)
            if (colOK)
                items.cellModel.setProperty(col * items.boardSize + row, "flash_", true)
        }

        diag1OK = diag1OK && items.cellModel.get(row * items.boardSize + row).found_            // check diagonals on the fly
        diag2OK = diag2OK && items.cellModel.get((row + 1) * items.boardSize - row - 1).found_
        diag1Dead = diag1Dead || items.cellModel.get(row * items.boardSize + row).failed_
        diag2Dead = diag2Dead || items.cellModel.get((row + 1) * items.boardSize - row - 1).failed_

        completed = completed || rowOK || colOK
    }
    // if a diagonal is completed, flash the numbers
    if (diag1OK)
        for (row = 0; row < items.boardSize; row++)
            items.cellModel.setProperty(row * items.boardSize + row, "flash_", true)
    if (diag2OK)
        for (row = 0; row < items.boardSize; row++)
            items.cellModel.setProperty((row + 1) * items.boardSize - row - 1, "flash_", true)

    // check if it's still possible to complete
    if ((deadRowCount === items.boardSize) && (deadColCount === items.boardSize) && diag1Dead && diag2Dead)
        impossible = true

    completed = completed || impossible || diag1OK || diag2OK
    if (completed) {
        items.board.enabled = false
        items.progressTimer.stop()
        if (impossible) {
            items.badAnswerSound.play()
            items.board.opacity = 0.5
            items.board.startAnimation()
        } else {
            items.score.playWinAnimation()
            items.goodAnswerSound.play()
            items.progressTimer.stop()
        }
    } else {
        askQuestion()
    }
}

function checkAnswer(idx, value) {
    items.lastIndex = cellsList[items.indexCellList]
    var number = items.cellModel.get(items.lastIndex).value_
    if (number === value) {
        items.cellModel.setProperty(idx, "found_", true)
    } else {
        items.cellModel.setProperty(idx, "failed_", true)
        items.cellModel.setProperty(items.lastIndex, "blink_", true)
    }

    const index = cellsList.indexOf(idx)
    if (index > -1)
      cellsList.splice(index, 1)
    checkCompleted()
}

function timedOut() {
    items.cellModel.setProperty(cellsList[items.indexCellList], "failed_", true)
    const index = cellsList.indexOf(cellsList[items.indexCellList])
    if (index > -1)
      cellsList.splice(index, 1)
    checkCompleted()
}

function buildAddition(num) {
    var remainder = randRange(1, num - 1)
    items.theQuestion = `${remainder} + ${num - remainder} =`
}

function buildSubtraction(num) {
    var remainder = randRange(num + 1, num + 10)
    items.theQuestion = `${remainder + num} - ${remainder} =`
}

function buildMultiplication(num) {
    var multiplier = 1
    var multiplicand = 1
    if (num !== 0) {
        var factors = Core.shuffle(primeFactorization(num))
        var spliceIndex = randRange(1, factors.length - 1)
        var firsts = factors.splice(1, spliceIndex)     // Split factors in two groups
        if (firsts.length < 1)                          // firsts can't be empty
            firsts = [ 1 ]
        console.log(num, firsts, factors)
        // var multiplier = 1
        // var multiplicand = 1
        while (firsts.length)                           // Multiply all elements of firsts
            multiplier *= firsts.pop()
        while (factors.length)                          // Multiply all elements of factors
            multiplicand *= factors.pop()
    } else {    // Need a special case for zero
        var pair = [ 0, randRange(items.levels[items.currentLevel].rangeMin, items.levels[items.currentLevel].rangeMax) ]
        Core.shuffle(pair)
        multiplier = pair[0]
        multiplicand = pair[1]
    }

    items.theQuestion = `${multiplier} × ${multiplicand} =`
}

function buildDivision(num) {
    var multiplier = randRange(1, 9)
    items.theQuestion = `${multiplier * num} ÷ ${multiplier} =`
}

function initAddition() {
    for (var i = 0; i < items.boardSize * items.boardSize; i++) {
        items.cellModel.append(
                    {   value_: randRange(2 * items.levels[items.currentLevel].rangeMin, 2 * items.levels[items.currentLevel].rangeMax),
                        found_: false,
                        failed_: false,
                        flash_: false,
                        blink_: false
                    })
        cellsList.push(i)
    }
}

function initSubtraction() {
    for (var i = 0; i < items.boardSize * items.boardSize; i++) {
        items.cellModel.append(
                    {   value_: randRange(items.levels[items.currentLevel].rangeMin, items.levels[items.currentLevel].rangeMax),
                        found_: false,
                        failed_: false,
                        flash_: false,
                        blink_: false
                    })
        cellsList.push(i)
    }
}

function initMultiplication() {
    for (var i = 0; i < items.boardSize * items.boardSize; i++) {
        items.cellModel.append(
                    {   value_: randRange(items.levels[items.currentLevel].rangeMin, items.levels[items.currentLevel].rangeMax) *
                                randRange(items.levels[items.currentLevel].rangeMin, items.levels[items.currentLevel].rangeMax),
                        found_: false,
                        failed_: false,
                        flash_: false,
                        blink_: false
                    })
        cellsList.push(i)
    }
}

function initDivision() {
    for (var i = 0; i < items.boardSize * items.boardSize; i++) {
        items.cellModel.append(
                    {   value_: randRange(items.levels[items.currentLevel].rangeMin, items.levels[items.currentLevel].rangeMax) *
                                randRange(items.levels[items.currentLevel].rangeMin, items.levels[items.currentLevel].rangeMax),
                        found_: false,
                        failed_: false,
                        flash_: false,
                        blink_: false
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
