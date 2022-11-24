/* GCompris - tens_complement3.js
 *
 * SPDX-FileCopyrightText: 2022 Samarth Raj <mailforsamarth@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library
.import QtQuick 2.12 as Quick
.import "../../core/core.js" as Core

var currentLevel = 0;
var numberOfLevel;
var currentSubLevel = 0;
var numberOfSubLevel;
var items;
var selected = -1;
var numArray = [];
var questionArrayValue = [null, "+", null, "=", null];
var answerArrayValue = ["(", null, "+", null, ")", "+", null, "=", null];
var indexOfNumberInAnswerArray = [1, 3, 6];
var selectedAnswerCardRow = -1;
var selectedAnswerCardIndex = -1;
var datasets;

function start(items_) {
    items = items_
    currentLevel = 0
    initLevel()
}

function stop() {
}

function initLevel() {
    items.bar.level = currentLevel + 1;
    items.score.currentSubLevel = currentSubLevel + 1;
    numberOfLevel = items.levels.length;
    numberOfSubLevel = items.levels[currentLevel].value.length;
    items.score.numberOfSubLevels = numberOfSubLevel;
    items.okButton.visible = false;
    var shuffledDatasetArray = [];
    for(var indexForShuffledArray = 0; indexForShuffledArray < numberOfSubLevel; indexForShuffledArray++) {
        shuffledDatasetArray.push(indexForShuffledArray);
    }
    Core.shuffle(shuffledDatasetArray);
    datasets = items.levels[currentLevel].value[shuffledDatasetArray[currentSubLevel]];
    clearAllListModels();
    for(var i = 0; i < 6; i++) {
        var card = {
            "value": datasets.numberValue[i].toString(),
            "visibility": true,
            "index": i,
            "row": 1,
            "cardSize": items.cardSize,
            "backgroundColor": "#FFFB9A",
            "borderColor": "black",
            "isAnswerCard": false,
            "isNumberContainerCard": true
        }
        items.cardListModel.append(card);
    }

    /////// TODO for loop for all the items...
    // Maybe at same time rework of the datasets
    var megaModel = {
        "addition": [],
        "secondRow": [],
        "isValidationImageVisible": false,
        "isGood": false
    };

    var indexCounter = 0;
    for(var i = 0; i < questionArrayValue.length; i++) {
        var isNumber = true;
        if(questionArrayValue[i] == "+" || questionArrayValue[i] == "(" || questionArrayValue[i] == ")" || questionArrayValue[i] == "=") {
            isNumber = false;
        }
        else {
            questionArrayValue[i] = datasets.questionValue[indexCounter].toString();
            indexCounter++;
        }
        var card = {
            "value": questionArrayValue[i].toString(),
            "visibility": true,
            "index": i,
            "row": 1,
            "cardSize": 100,
            "backgroundColor": isNumber ? "#FFFB9A" : "#88A2FE",
            "borderColor": isNumber ? "black" : "#88A2FE",
            "isAnswerCard": false,
            "isNumberContainerCard": false
        }
        megaModel.addition.push(card);
    }
    indexCounter = 0;
    for(var i = 0; i < answerArrayValue.length; i++) {
        var isNumber = true;
        if(answerArrayValue[i] == "+" || answerArrayValue[i] == "(" || answerArrayValue[i] == ")" || answerArrayValue[i] == "=") {
            isNumber = false;
        }
        else {
            answerArrayValue[i] = datasets.splitValue[indexCounter].toString();
            indexCounter++;
        }
        var card = {
            "value": answerArrayValue[i].toString(),
            "visibility": true,
            "index": i,
            "row": 1,
            "cardSize": 100,
            "backgroundColor": isNumber ? "#FFFB9A" : "#95F2F8",
            "borderColor": isNumber ? "black" : "#95F2F8",
            "isAnswerCard": answerArrayValue[i] == "?" ? true : false,
            "isNumberContainerCard": false
        }
        megaModel.secondRow.push(card);
    }
    items.holderListModel.append(megaModel);
}

function nextLevel() {
    if(numberOfLevel <= ++currentLevel) {
        currentLevel = 0;
    }
    currentSubLevel = 0;
    initLevel();
}

function nextSubLevel() {
    if(numberOfSubLevel <= ++currentSubLevel) {
        currentSubLevel = 0;
        nextLevel();
    }
    initLevel();
}

function previousLevel() {
    if(--currentLevel < 0) {
        currentLevel = numberOfLevel - 1
    }
    initLevel();
}

function updateAllCardsToInitialSize() {
    for( var i = 0; i < 6; i++) {
        items.cardListModel.setProperty(i, "cardSize", items.cardSize);
    }
}

function updateSize() {
    if(selected != -1) {
        items.cardListModel.setProperty(selected, "cardSize", items.cardSize  * 1.1);
    }
}

function hideSelectedNumberCard() {
    items.cardListModel.setProperty(selected, "visibility", false);
}

function getEnteredCard() {
    if(selected == -1) {
        return "?";
    }
    hideSelectedNumberCard();
    var tempSelected = selected;
    selected = -1;
    return items.cardListModel.get(tempSelected).value.toString();
}

function reappearNumberCard(value) {
    for(var i = 0; i < datasets.numberValue.length; i++) {
        if(value == datasets.numberValue[i] && items.cardListModel.get(i).visibility == false) {
            items.cardListModel.setProperty(i, "visibility", true);
            break;
        }
    }
    updateAllCardsToInitialSize()
}

function clearAllListModels() {
    items.cardListModel.clear();
    items.holderListModel.clear();
}

function showOkButton() {
    var checkQuestionMark = true;
    for(var i = 0; i < items.holderListModel.count; i++) {
        var equation = items.holderListModel.get(i).secondRow;
        for(var j = 0; j < equation.count; j++) {
            var answer = equation.get(j);
            if(answer.value == "?") {
                checkQuestionMark = false;
                break;
            }
        }
    }

    items.okButton.visible = checkQuestionMark;
    return checkQuestionMark;
}

function checkAnswer() {
    var allOk = true;
    for(var i = 0; i < items.holderListModel.count; i++) {
        var check = true;
        var equation = items.holderListModel.get(i);
        var solution = equation.secondRow;
        if(parseInt(solution.get(indexOfNumberInAnswerArray[0]).value) + parseInt(solution.get(indexOfNumberInAnswerArray[1]).value) != 10) {
            check = false;
        }
        if(parseInt(solution.get(indexOfNumberInAnswerArray[1]).value) + parseInt(solution.get(indexOfNumberInAnswerArray[2]).value) != 9) {// TODO FIXME, not 9
            check = false;
        }
        if(!check) {
            allOk = false;
        }
        equation.isValidationImageVisible = true;
        equation.isGood = check;
    }
    if(allOk) {
        items.bonus.good("flower");
    }
    else {
        items.bonus.bad("flower");
    }
}
