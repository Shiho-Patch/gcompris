/* GCompris - tens_complement_2.js
 *
 * SPDX-FileCopyrightText: 2022 Samarth Raj <mailforsamarth@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library

var currentLevel = 0;
var numberOfLevel;
var items;
var selectedValues;
var datasets;
var correctAnswerImage = "qrc:/gcompris/src/core/resource/apply.svg"
var wrongAnswerImage = "qrc:/gcompris/src/core/resource/cancel.svg"
var currentDatasetLevel = 0;
var numberOfDatasetLevel;

function start(items_) {
    items = items_
    currentLevel = 0
    initLevel()
}

function stop() {
}

function initLevel() {
    items.bar.level = currentLevel + 1;
    numberOfDatasetLevel = items.levels.length;
    numberOfLevel = items.levels[currentDatasetLevel].value.length * numberOfDatasetLevel;
    datasets = items.levels[currentDatasetLevel].value[currentLevel];
    items.equations.clear();
    selectedValues = [];

    for(var indexOfListModel = 0; indexOfListModel < datasets.length; indexOfListModel++) {
        var numberCardCounter = 1;
        var model = createNewListModel();
        var valueArray = getValueArray(indexOfListModel);
        for(var indexOfDisplayArray = 0; indexOfDisplayArray < valueArray.length; indexOfDisplayArray++) {
            var isNumber = true;
            if(valueArray[indexOfDisplayArray] == "+" || valueArray[indexOfDisplayArray] == "(" || valueArray[indexOfDisplayArray] == ")" || valueArray[indexOfDisplayArray] == "=") {
                isNumber = false;
            }
            var numberCard = {
                "type": "numberCard",
                "bgColor": "#FFFB9A",
                "borderColor": "black",
                "value": valueArray[indexOfDisplayArray].toString(),
                "rowNumber": indexOfListModel + 1,
                "columnNumber": indexOfDisplayArray + 1,
                "selected": false,
                "numberCardPosition": numberCardCounter,
                "totalNumberCards": datasets[0].numberValue.length + 1
            }
            var symbolCard= {
                "type": "symbolCard",
                "bgColor": "#95F2F8",
                "borderColor": "#95F2F8",
                "value": valueArray[indexOfDisplayArray].toString()
            }
            if(isNumber) {
                model.append(numberCard);
                numberCardCounter++;
            }
            else {
                model.append(symbolCard);
            }
        }
        items.equations.append({
            "row": model,
            "isGood": "-1"
        });
    }
}

function createNewListModel() {
    var newListModel = Qt.createQmlObject('import QtQuick 2.2; \ ListModel {}', items.background);
    return newListModel;
}

function getValueArray(indexOfListModel) {
    var valueArray = [];
    var countOfNumbersInDataset = datasets[indexOfListModel].numberValue.length;
    for(var i = 0; i < Math.floor(countOfNumbersInDataset/2); i++) {
        valueArray.push("(","x", "+", "x",")");
        if(i != Math.floor(countOfNumbersInDataset/2) - 1) {
            valueArray.push("+");
        }
    }
    if(countOfNumbersInDataset%2 != 0) {
        valueArray.push("+", "x");
    }
    valueArray.push("=");
    var indexOfNumberValue = 0;
    var totalSum = 0;
    for(var i = 0; i < valueArray.length - 1; i++) {
        if(valueArray[i] == "+" || valueArray[i] == "(" || valueArray[i] == ")" || valueArray[i] == "=")  {
            continue;
        }
        else {
            valueArray[i] = datasets[indexOfListModel].numberValue[indexOfNumberValue];
            totalSum += parseInt(valueArray[i]);
            indexOfNumberValue++;
        }
    }
    valueArray.push(totalSum.toString());
    return valueArray;
}

function resetSize() {
    for(var indexOfRows = 0; indexOfRows < items.equations.count; indexOfRows++) {
        for(var indexOfCards = 0; indexOfCards < items.equations.get(indexOfRows).row.count; indexOfCards++) {
            items.equations.get(indexOfRows).row.setProperty(indexOfCards, "selected", false);
        }
    }
}

function swapNumberCards() {
    var firstClickedValue = items.equations.get(selectedValues[0].rowNumber - 1).row.get(selectedValues[0].columnNumber - 1).value;
    var secondClickedValue = items.equations.get(selectedValues[0].rowNumber - 1).row.get(selectedValues[1].columnNumber - 1).value;
    items.equations.get(selectedValues[0].rowNumber - 1).row.setProperty(selectedValues[1].columnNumber - 1, "value", firstClickedValue);
    items.equations.get(selectedValues[0].rowNumber - 1).row.setProperty(selectedValues[0].columnNumber - 1, "value", secondClickedValue);
    selectedValues.length = 0;
}

function selectedCard(column, row, numberCardPosition) {
    var card = {
        rowNumber: row,
        columnNumber: column,
        numberCardPosition: numberCardPosition
    }
    selectedValues.push(card);
    if(selectedValues.length == 2) {
        if(selectedValues[0].rowNumber == selectedValues[1].rowNumber) {
            swapNumberCards();
        }
        else {
            selectedValues.length = 0;
        }
        resetSize();
    }
}

function nextLevel() {
    if(numberOfLevel <= ++currentLevel) {
        currentLevel = 0;
    }
    initLevel();
}

function nextDatasetLevel() {
    if(numberOfDatasetLevel <= ++currentDatasetLevel) {
        currentDatasetLevel = 0;
    }
    currentLevel = 0;
    initLevel();
}

function previousLevel() {
    if(--currentLevel < 0) {
        currentLevel = numberOfLevel - 1;
    }
    initLevel();
}

function checkAnswer() {
    for(var indexOfRows = 0; indexOfRows < items.equations.count; indexOfRows++) {
        var numberCardCounter = 0;
        var sum = 0;
        var isRowCorrect = true;
        for(var indexOfCards = 0; indexOfCards < items.equations.get(indexOfRows).row.count - 1; indexOfCards++) {
            if(items.equations.get(indexOfRows).row.get(indexOfCards).type == "numberCard") {
                if(numberCardCounter != 2) {
                    sum += parseInt(items.equations.get(indexOfRows).row.get(indexOfCards).value);
                }
                numberCardCounter++;
                if(numberCardCounter == 2) {
                    if(sum != 10) {
                        isRowCorrect = false;
                    }
                    numberCardCounter = 0;
                    console.log(sum);
                    sum = 0;
                }
            }
        }
        items.equations.get(indexOfRows).isGood = isRowCorrect ? "correct" : "wrong";
        console.log(items.equations.get(indexOfRows).isGood);
    }
}
