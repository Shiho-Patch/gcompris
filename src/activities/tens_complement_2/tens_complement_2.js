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
var currentDatasetLevel = 0;
var numberOfDatasetLevel;

function start(items_) {
    items = items_
    currentLevel = 0
    initLevel()
}

function stop() {
    destroyListModels();
}

function initLevel() {
    items.bar.level = currentLevel + 1;
    numberOfDatasetLevel = items.levels.length;
    numberOfLevel = items.levels[currentDatasetLevel].value.length * numberOfDatasetLevel;
    datasets = items.levels[currentDatasetLevel].value[currentLevel];
    destroyListModels();
    selectedValues = [];
    for(var indexOfListModel = 0; indexOfListModel < datasets.length; indexOfListModel++) {
        var model = createNewListModel(items.background);
        var valueArray = getValueArray(datasets[indexOfListModel].numberValue);
        for(var indexOfDisplayArray = 0; indexOfDisplayArray < valueArray.length - 1; indexOfDisplayArray++) {
            var isNumber = true;
            if(valueArray[indexOfDisplayArray] == "+" || valueArray[indexOfDisplayArray] == "(" || valueArray[indexOfDisplayArray] == ")" || valueArray[indexOfDisplayArray] == "=") {
                isNumber = false;
            }
            var numberCard = {
                "type": "numberCard",
                "value": valueArray[indexOfDisplayArray].toString(),
                "rowNumber": indexOfListModel,
                "columnNumber": indexOfDisplayArray,
                "selected": false,
                "selectable": true
            }
            var symbolCard= {
                "type": "symbolCard",
                "value": valueArray[indexOfDisplayArray].toString()
            }
            if(isNumber) {
                model.append(numberCard);
            }
            else {
                model.append(symbolCard);
            }
        }
        var resultCard = {
            "type": "resultCard",
            "value": valueArray[valueArray.length - 1].toString(),
        }
        model.append(resultCard);
        items.equations.append({
            "listmodel": model,
            "isGood": false,
            "isValidationImageVisible": false
        });
    }
}

/*
 * This function destroys list models to prevent memory leak.
 */
function destroyListModels() {
    for(var i = 0; i < items.equations.count; i++) {
        items.equations.get(i).listmodel.destroy();
    }
    items.equations.clear();
}

/*
 * This function creates a new list model and attaches it to a parent qml item.
 */
function createNewListModel(parent) {
    var newListModel = Qt.createQmlObject('import QtQuick 2.2; \ ListModel {}', parent);
    return newListModel;
}

/*
 * For a given array of numbers this function returns an array of elements to be displayed.
 * It calculates the number of pairs to display and an additional number if the size is odd.
 */
function getValueArray(numberArray) {
    var valueArray = [];
    var countOfNumbers = numberArray.length;
    var totalSum = 0;
    var numberOfPairs = Math.floor(countOfNumbers/2);
    var indexOfNumberValue = 0;
    for(var i = 0; i < numberOfPairs; i++) {
        valueArray.push("(");
        valueArray.push(numberArray[indexOfNumberValue].toString());
        totalSum += numberArray[indexOfNumberValue];
        indexOfNumberValue++;
        valueArray.push("+");
        valueArray.push(numberArray[indexOfNumberValue].toString());
        totalSum += numberArray[indexOfNumberValue];
        indexOfNumberValue++;
        valueArray.push(")");
        if(i != numberOfPairs - 1) {
            valueArray.push("+");
        }
    }
    if(countOfNumbers%2 != 0) {
        valueArray.push("+");
        valueArray.push(numberArray[indexOfNumberValue].toString());
        totalSum += numberArray[indexOfNumberValue];
    }
    valueArray.push("=");
    valueArray.push(totalSum.toString());
    return valueArray;
}

function resetSize() {
    for(var indexOfRows = 0; indexOfRows < items.equations.count; indexOfRows++) {
        for(var indexOfCards = 0; indexOfCards < items.equations.get(indexOfRows).listmodel.count; indexOfCards++) {
            items.equations.get(indexOfRows).listmodel.setProperty(indexOfCards, "selected", false);
        }
    }
}

function swapNumberCards() {
    var selectedEquation = items.equations.get(selectedValues[0].rowNumber).listmodel;
    var firstPosition = Math.min(selectedValues[0].columnNumber, selectedValues[1].columnNumber);
    var secondPosition = Math.max(selectedValues[0].columnNumber, selectedValues[1].columnNumber);
    if(firstPosition != secondPosition) {
        selectedEquation.move(firstPosition, secondPosition, 1);
        selectedEquation.move(secondPosition - 1, firstPosition, 1);
    }
    for(var indexForEquations = 0; indexForEquations < items.equations.count; indexForEquations++) {
        for(var indexForListmodel = 0; indexForListmodel < items.equations.get(indexForEquations).listmodel.count; indexForListmodel++) {
            items.equations.get(indexForEquations).listmodel.setProperty(indexForListmodel, "columnNumber", indexForListmodel);
        }
    }
    selectedValues.length = 0;
}

function selectedCard(column, row) {
    var card = {
        rowNumber: row,
        columnNumber: column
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
    var isAllCorrect = true;
    for(var indexOfRows = 0; indexOfRows < items.equations.count; indexOfRows++) {
        var numberCardCounter = 0;
        var sum = 0;
        var isRowCorrect = true;
        var currentEquation = items.equations.get(indexOfRows).listmodel;
        for(var indexOfCards = 0; indexOfCards < currentEquation.count - 1; indexOfCards++) {
            if(currentEquation.get(indexOfCards).type == "numberCard") {
                if(numberCardCounter != 2) {
                    sum += parseInt(currentEquation.get(indexOfCards).value);
                }
                numberCardCounter++;
                if(numberCardCounter == 2) {
                    if(sum != 10) {
                        isRowCorrect = false;
                    }
                    numberCardCounter = 0;
                    sum = 0;
                }
            }
        }
        items.equations.get(indexOfRows).isGood = isRowCorrect;
        items.equations.get(indexOfRows).isValidationImageVisible = true;
        isAllCorrect = isAllCorrect & isRowCorrect;
    }
    isAllCorrect ? items.bonus.good("flower") : items.bonus.bad("flower");
}
