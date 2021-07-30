/* GCompris - oware.js
 *
 * SPDX-FileCopyrightText: 2021 Harsh Kumar <hadron43@yahoo.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library
.import QtQuick 2.9 as Quick

var currentLevel = 0
var numberOfLevel = 4
var items
var url = "qrc:/gcompris/src/activities/oware/resource/";

// 1 -> player1, 2 ->player2
var turn

function start(items_) {
    items = items_
    currentLevel = 0
    initLevel()
}

function stop() {
}

function initLevel() {
    items.bar.level = currentLevel + 1
    items.board.init()
    items.player1score.beginTurn();
    items.hand1count = items.hand2count = 0
    turn = 1
}

function processMove(player, index) {
    if(turn !== player)
        return

    if(player === 1) {
        items.hand1count = items.pitListModel1.get(index).count
        items.pitListModel1.get(index).count = 0
    }
    else {
        items.hand2count = items.pitListModel2.get(index).count
        items.pitListModel2.get(index).count = 0
    }

    redistribute(index)
    switchTurn()
}

function switchTurn() {
    if(turn === 1) {
        turn = 2
        items.player1score.endTurn()
        items.player2score.beginTurn()
    }
    else {
        turn = 1
        items.player2score.endTurn()
        items.player1score.beginTurn()
    }
}

function nextAntiClockwise(posObject) {
    // posObject.player, posObject.index
    if(posObject.player === 1) {
        if(posObject.index === 0)
            posObject.player++
        else
            posObject.index--
    }
    else {
        if(posObject.index === items.pitListModel1.count - 1)
            posObject.player--
        else
            posObject.index++
    }
}

function redistribute(beginIndex) {
    var posObject = {
        player: turn,
        index: beginIndex
    }

    while(items.hand1count || items.hand2count) {
        nextAntiClockwise(posObject)

        // skip if back to original pit
        if(posObject.player === turn && posObject.index === beginIndex)
            continue

        // incremement count of seeds in corresponding pit
        if(posObject.player === 1) {
            items.pitListModel1.get(posObject.index).count++

            var count = items.pitListModel1.get(posObject.index).count
            if(posObject.player !== turn && (count === 2 || count === 3)) {
                if(turn === 1)
                    items.player1score.playerScore += count
                else
                    items.player2score.playerScore += count
                items.pitListModel1.get(posObject.index).count = 0
            }
        }
        else {
            items.pitListModel2.get(posObject.index).count++

            var count = items.pitListModel2.get(posObject.index).count
            if(posObject.player !== turn && (count === 2 || count === 3)) {
                if(turn === 1)
                    items.player1score.playerScore += count
                else
                    items.player2score.playerScore += count
                items.pitListModel2.get(posObject.index).count = 0
            }
        }

        // reduce count in hand
        if(turn === 1)
            items.hand1count--
        else
            items.hand2count--
    }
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
