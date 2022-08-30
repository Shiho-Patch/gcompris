/* GCompris - tens_complement_2.js
 *
 * SPDX-FileCopyrightText: 2022 Samarth Raj <mailforsamarth@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library
.import QtQuick 2.12 as Quick

var currentLevel = 0;
var numberOfLevel;
var items;
var displayArray = [
    ["(",null, "+", null, ")", "+","(", null, "+", null, ")", "=", null],
    ["(",null, "+", null, ")", "+","(", null, "+", null, ")", "+", null, "=", null],
    ["(",null, "+", null, ")", "+","(", null, "+", null, ")", "+", "(", null, "+", null, ")", "=", null]
];
var selectedValues;
var valueArray;
var equationsArray = [];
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
    items.validationImage1 = "-1";
    items.validationImage2 = "-1";
    items.validationImage3 = "-1";
    items.firstCardListModel.clear();
    items.secondCardListModel.clear();
    items.thirdCardListModel.clear();
    selectedValues = [];
    equationsArray.length = 0;
    valueArray = displayArray[currentLevel];
    items.numberOfCards = valueArray.length;
    var countForNumbersInDataset = 0;
    for(var i = 0; i < valueArray.length - 1; i++) {
        if(valueArray[i] == null) {
            valueArray[i] = datasets[0].numberValue[countForNumbersInDataset];
            countForNumbersInDataset++;
        }
    }
    valueArray[valueArray.length - 1] = datasets[0].totalSum;
    var numberCardCounter = 1;
    for(var i = 0;i < valueArray.length; i++) {
        var isNumber = true;
        if(valueArray[i] == "+" || valueArray[i] == "(" || valueArray[i] == ")" || valueArray[i] == "=") {
            isNumber = false;
        }
        var numberCard = {
            "type": "numberCard", // if the card is numberCard the value is 1 else 0.
            "bgColor": "#FFFB9A",
            "borderColor": "black",
            "value": valueArray[i].toString(),
            "rowNumber": 1,
            "columnNumber": i + 1,
            "selected": false,
            "numberCardPosition": numberCardCounter,
            "totalNumberCards": datasets[0].numberValue.length + 1
        }
        var symbolCard= {
            "type": "symbolCard",
            "bgColor": "#95F2F8",
            "borderColor": "#95F2F8",
            "value": valueArray[i].toString()
        }
        if(isNumber) {
            items.firstCardListModel.append(numberCard);
            items.secondCardListModel.append(numberCard);
            items.thirdCardListModel.append(numberCard);
            numberCardCounter++;
        }
        else {
            items.firstCardListModel.append(symbolCard);
            items.secondCardListModel.append(symbolCard);
            items.thirdCardListModel.append(symbolCard);
        }
    }

    modifyNumberValueInListModel(items.secondCardListModel);
    modifyNumberValueInListModel(items.thirdCardListModel);

    for(var i = 0; i < datasets.length; i++) { // storing all the values in an array of array (like a matrix) to check answers when okButton is pressed.
        var tempArray = [];
        for(var j = 0; j < datasets[i].numberValue.length; j++) {
            tempArray.push(datasets[i].numberValue[j]);
        }
        equationsArray.push(tempArray);
    }
}

function modifyNumberValueInListModel(list) { // this function changes the numbers values in the listModel as per the dataset for second and third listModel.
    var datasetNumber;
    if(list == items.secondCardListModel) {
        datasetNumber = 1;
    }
    else {
        datasetNumber = 2;
    }
    var countOfNumbers = 0;
    for(var i = 0; i < valueArray.length; i++) {
        list.setProperty(i, "rowNumber", datasetNumber + 1);
        if(valueArray[i] >= '1' && valueArray[i] <= '9') {
            list.setProperty(i, "value", datasets[datasetNumber].numberValue[countOfNumbers].toString());
            countOfNumbers++;
        }
    }
    list.setProperty(valueArray.length-1, "value", datasets[datasetNumber].totalSum.toString());
}

function displayAnswerArray() {
    for(var i = 0; i < equationsArray.length; i++) {
        for(var j = 0; j < equationsArray[i].length; j++) {
            console.log(equationsArray[i][j]);
        }
        console.log()
    }
}

function enlargeSelectedCard(row, col) {
    if(row - 1 == 0) {
        items.firstCardListModel.setProperty(col - 1, "selected", true);
    }
    else if(row - 1 == 1) {
        items.secondCardListModel.setProperty(col - 1, "selected", true);
    }
    else {
        items.thirdCardListModel.setProperty(col - 1, "selected", true);
    }
}

function resetSize() {
    for(var i = 0; i < valueArray.length; i++) {
        items.firstCardListModel.setProperty(i, "selected", false);
        items.secondCardListModel.setProperty(i, "selected", false);
        items.thirdCardListModel.setProperty(i, "selected", false);
    }
}

function updateEquationsArray(list, row, position1, position2, numberCardPosition1, numberCardPosition2) {
    equationsArray[row][numberCardPosition1] = list.get(position1).value.toString();
    equationsArray[row][numberCardPosition2] = list.get(position2).value.toString();
}

function swapNumberInsideList(list, position1, position2) {
    var firstClickedValue = list.get(position1).value.toString();
    var secondClickedValue = list.get(position2).value.toString();
    list.setProperty(position1, "value", secondClickedValue);
    list.setProperty(position2, "value", firstClickedValue);
}

function swapCardsAndUpdateAnswerArray(list) {
    swapNumberInsideList(list, selectedValues[0].columnNumber - 1, selectedValues[1].columnNumber - 1);
    updateEquationsArray(list, selectedValues[0].rowNumber - 1, selectedValues[0].columnNumber - 1, selectedValues[1].columnNumber - 1, selectedValues[0].numberCardPosition - 1, selectedValues[1].numberCardPosition - 1);
}

function swapNumberCards() {
    switch(selectedValues[0].rowNumber) {
        case 1:
            swapCardsAndUpdateAnswerArray(items.firstCardListModel);
            break;
        case 2:
            swapCardsAndUpdateAnswerArray(items.secondCardListModel);
            break;
        case 3:
            swapCardsAndUpdateAnswerArray(items.thirdCardListModel);
            break;
    }
    selectedValues.length = 0;
}

function selectedCard(column, row, numberCardPosition) {
    enlargeSelectedCard(row, column);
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
    var check = [];
    for(var i = 0; i < equationsArray.length; i++) {
        check.push(true);
    }
    for(var row = 0; row < equationsArray.length; row++) {
        var isGood = true;
        for(var col = 1; col < equationsArray[row].length; col+=2) {
            if(parseInt(equationsArray[row][col-1]) + parseInt(equationsArray[row][col]) != 10) {
                isGood = false;
                continue;
            }
        }
        if(!isGood) {
            check[row] = false;
        }
    }
    check[0] ? items.validationImage1 = "correct" : items.validationImage1 = "wrong";
    check[1] ? items.validationImage2 = "correct" : items.validationImage2 = "wrong";
    check[2] ? items.validationImage3 = "correct" : items.validationImage3 = "wrong";
    check[0] && check[1] && check[2] ? items.bonus.good("flower") : items.bonus.bad("flower");
}
