/* GCompris - comparator.js
 *
 * SPDX-FileCopyrightText: 2022 Aastha Chauhan <aastha.chauhan01@gmail.com>
 *
 * Authors:
 *   Aastha Chauhan <aastha.chauhan01@gmail.com>
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
.pragma library

var currentLevel = 0
var numberOfLevel
var items

function start(items_) {
    items = items_
    currentLevel = 0
    numberOfLevel = items.levels.length
    initLevel()
}

function stop() {
}

function initLevel() {
    items.bar.level = currentLevel + 1
    items.dataListModel.clear()
    items.numberOfRowsCompleted = 0
    var minValue = items.levels[currentLevel].minValue
    var maxValue = items.levels[currentLevel].maxValue
    var count = items.levels[currentLevel].count
    //RandomDataset
    if(items.levels[currentLevel].random) {
        for(var i = 0; i < count; ++i) {
            var leftHandSide = Math.floor(Math.random() * (maxValue - minValue)) + minValue
            var rightHandSide = Math.floor(Math.random() * (maxValue - minValue)) + minValue
            items.dataListModel.append({
                "leftHandSide": leftHandSide.toString(),
                "rightHandSide": rightHandSide.toString(),
                "symbol": "",
                "evaluate": true
            })
        }
    }
    //fixedDataset
    else {
        count = items.levels[currentLevel].values.length
        for(var i = 0; i < count; i++) {
            var leftHandSide = items.levels[currentLevel].values[i][0]
            var rightHandSide = items.levels[currentLevel].values[i][1]
            items.dataListModel.append({
                "leftHandSide": leftHandSide.toString(),
                "rightHandSide": rightHandSide.toString(),
                "symbol": "",
                "evaluate": true
            })
        }
    }
    // Refresh the bindings by forcing a change of value and always select the first line by default
    items.selectedLine = 1;
    items.selectedLine = 0;
}

function checkAnswer() {
    var finalEvaluate = true

    for(var i = 0; i < items.dataListModel.count; ++i) {
        var line = items.dataListModel.get(i);
        if(!evaluateAnswer(line)) {
            finalEvaluate = false;
            line.evaluate = false;
        }
    }

    if(finalEvaluate) {
        items.bonus.good('flower')
    }
    else {
        items.bonus.bad('flower')
    }
}


function evaluateAnswer(line) {
    var leftHandSide = line.leftHandSide
    var rightHandSide = line.rightHandSide
    var symbol = line.symbol

    var isCorrectAnswer = true;

    if((leftHandSide < rightHandSide) && ( symbol !== "<" )) {
        isCorrectAnswer= false
    }
    else if ((leftHandSide > rightHandSide) && ( symbol !== ">" )) {
        isCorrectAnswer = false
    }
    else if ((leftHandSide === rightHandSide) && ( symbol !== "=")) {
        isCorrectAnswer = false
    }
    return isCorrectAnswer;
}

function mouseAreaAction(index) {
    items.selectedLine = index;
}

function upAction() {
    if (items.selectedLine > 0) {
        items.selectedLine --
    }
}

function downAction() {
    if (items.selectedLine < (items.dataListModel.count - 1)) {
        items.selectedLine ++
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
