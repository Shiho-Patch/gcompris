/* GCompris - kenken.js
 *
 * SPDX-FileCopyrightText: 2023 Johnny Jazeix <jazeix@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library
.import QtQuick 2.12 as Quick
.import "qrc:/gcompris/src/core/core.js" as Core

var currentLevel = 0
var numberOfLevel
var items
var symbols
var url = "qrc:/gcompris/src/activities/kenken/resource/"

var regions = [];
var regionsIndexes = []; // Easier to browse

function start(items_) {
    items = items_
    currentLevel = 0
    items.score.currentSubLevel = 1
    numberOfLevel = items.levels.length
    // Shuffle all levels
    for(var nb = 0 ; nb < items.levels.length ; ++ nb) {
        Core.shuffle(items.levels[nb]["data"]);
    }

    initLevel()
}

function stop() {
}

function initLevel() {
    items.bar.level = currentLevel + 1;
    items.score.numberOfSubLevels = items.levels[currentLevel]["data"].length
    symbols = items.levels[currentLevel]["symbols"]

    for(var i = items.availablePiecesModel.model.count-1 ; i >= 0 ; -- i) {
        items.availablePiecesModel.model.remove(i);
    }
    items.kenkenModel.clear();

    var initialKenken = items.levels[currentLevel]["data"][items.score.currentSubLevel-1];

    items.columns = initialKenken.size
    items.rows = items.columns

    var regionsCount = initialKenken.regions.length;
    var operatorsPositions = [];
    regions = [];
    regionsIndexes = []; // Easier to browse

    for(var v = 0 ; v < regionsCount ; ++ v) {
        var regionDataset = initialKenken.regions[v];
        for (var c = 0 ; c < regionDataset.length ; ++ c) {
            var points = regionDataset[c].split(';');
            var currentRegion = {"indexes": [], "operator": "", "result": 0};
            var indexes = [];
            for (var p = 0 ; p < points.length ; ++ p) {
                var pointIndex = parseInt(points[p]);
                regionsIndexes[pointIndex] = v;
                indexes.push(pointIndex);
            }
            currentRegion.indexes = indexes;
            var result = regionDataset[c].split('|')[1];
            currentRegion.result = parseInt(result);
            var operator = regionDataset[c].split('|')[2];
            currentRegion.operator = operator;
            regions.push(currentRegion);
            // Easiest way to retrieve the top left info of the case
            var operatorResult = {"operator":"", "result": ""};
            operatorResult.operator = operator;
            operatorResult.result = result;
            operatorResult.result = result;
            operatorsPositions[indexes[0]] = operatorResult;
        }
    }
    print(JSON.stringify(regions));
    print(JSON.stringify(operatorsPositions));
    print(JSON.stringify(regionsIndexes));
    // Create grid
    for(var i = 0 ; i < items.rows ; ++ i) {
        for(var j = 0 ; j < items.columns ; ++ j) {
            var id = i*items.columns+j;
            var operator = "";
            var result = "";
            if(operatorsPositions[id] != undefined) {
                operator = operatorsPositions[id].operator;
                result = operatorsPositions[id].result;
            }

            // Get region for this index
            var region = regions[regionsIndexes[id]].indexes;
            // Check walls
            // Top
            var topWall = false;
            if(id < items.columns || region.indexOf(id-items.columns) == -1) {
                topWall = true;
            }
            // Bottom
            var bottomWall = false;
            if(id+items.columns >= items.columns*items.columns || region.indexOf(id+items.columns) == -1) {
                bottomWall = true;
            }
            // Left
            var leftWall = false;
            if(id%items.columns == 0 || region.indexOf(id-1) == -1) {
                leftWall = true;
            }
            // right
            var rightWall = false;
            if(id%items.columns == items.columns-1 || region.indexOf(id+1) == -1) {
                rightWall = true;
            }


            items.kenkenModel.append({
                                         'textValue': "", // Empty for now, TODO check if we want initial values, else remove it
                                         'initial': false, // remove this if we don't have default values
                                         'mState': "default",
                                         'resultValue': result,
                                         'operatorValue': operator,
                                         'topWall': topWall,
                                         'leftWall': leftWall,
                                         'rightWall': rightWall,
                                         'bottomWall': bottomWall
                                     })
        }
    }

    for(var line = 0 ; line < initialKenken.size ; ++ line) {
        items.availablePiecesModel.model.append({"imgName": (line+1)+".svg", "text": ""+(line+1)});
    }
}

function nextLevel() {
    items.score.currentSubLevel = 1
    if(numberOfLevel <= ++currentLevel) {
        currentLevel = 0
    }
    initLevel();
}

function previousLevel() {
    items.score.currentSubLevel = 1
    if(--currentLevel < 0) {
        currentLevel = numberOfLevel - 1
    }
    initLevel();
}

/*
 Code that increments the sublevel and level
 And bail out if no more levels are available
*/
function incrementLevel() {

    items.score.currentSubLevel ++

    if(items.score.currentSubLevel > items.score.numberOfSubLevels) {
        // Try the next level
        items.score.currentSubLevel = 1
        currentLevel ++
    }
    if(currentLevel >= numberOfLevel) {
        currentLevel = 0
    }
    initLevel();
}

function clickOn(caseX, caseY) {
    var initialKenken = items.levels[currentLevel]["data"][items.score.currentSubLevel-1];

    var currentCase = caseX + caseY * initialKenken.size;

    var currentSymbol = items.availablePiecesModel.model.get(items.availablePiecesModel.view.currentIndex);
    var isGood = isLegal(caseX, caseY, currentSymbol.text);
    /*
      If current case is empty, we look if it is legal and put the symbol.
      Else, we colorize the existing cases in conflict with the one pressed
    */
    if(items.kenkenModel.get(currentCase).textValue == "") {
        if(isGood) {
            items.audioEffects.play('qrc:/gcompris/src/core/resource/sounds/win.wav')
            items.kenkenModel.get(currentCase).textValue = currentSymbol.text
        } else {
            items.audioEffects.play('qrc:/gcompris/src/core/resource/sounds/smudge.wav')
        }
    }
    else {
        // Already a symbol in this case, we remove it
        items.audioEffects.play('qrc:/gcompris/src/core/resource/sounds/darken.wav')
        items.kenkenModel.get(currentCase).textValue = ""
    }

    if(isSolved()) {
        items.bonus.good("flower")
    }
}

// return true or false if the given number is possible
function isLegal(posX, posY, value) {

    var possible = true

    // Check this number is not already in a row
    var firstX = posY * items.columns;
    var lastX = firstX + items.columns-1;

    var clickedCase = posX + posY * items.columns;

    for (var x = firstX ; x <= lastX ; ++ x) {
        if (x == clickedCase)
            continue

        var rowValue = items.kenkenModel.get(x)

        if(value == rowValue.textValue) {
            items.kenkenModel.get(x).mState = "error";
            possible = false
        }
    }

    var firstY = posX;
    var lastY = items.kenkenModel.count - items.columns + firstY;

    // Check this number is not already in a column
    for (var y = firstY ; y <= lastY ; y += items.columns) {
        if (y == clickedCase)
            continue

        var colValue = items.kenkenModel.get(y)

        if(value == colValue.textValue) {
            items.kenkenModel.get(y).mState = "error";
            possible = false
        }
    }

    return possible
}

/*
 Return true or false if the given kenken is solved
 We don't really check it's solved, only that all squares
 have a value. This works because only valid numbers can
 be entered up front.
*/
function isSolved() {
    for(var i = 0 ; i < items.kenkenModel.count ; ++ i) {
        var value = items.kenkenModel.get(i).textValue;
        if(value == "")
            return false
    }
    // for each region, check if the count is correct
    for(var r = 0 ; r < regions.length ; ++ r) {
        var currentRegion = regions[r];
        var operator = currentRegion.operator;
        var result = operator == "*" ? 1 : 0;
        for(var index = 0 ; index < currentRegion.indexes.length ; ++ index) {
            var value = parseInt(items.kenkenModel.get(currentRegion.indexes[index]).textValue);
            if(operator == ":") {
                print(result, value);
                if(result == 0) {
                    result = value;
                }
                else {
                    if(result > value) {
                        result = result / value;
                    }
                    else {
                        result = value / result;
                    }
                }
            }
            else if(operator == "-") {
                if(result == 0) {
                    result = value;
                }
                else {
                    if(result > value) {
                        result = result - value;
                    }
                    else {
                        result = value - result;
                    }
                }
            }
            else if(operator == "*") {
                result = result * value;
            }
            else if(operator == "+") {
                result = result + value;
            }
            else {
                result = value;
            }
        }
        if(result != currentRegion.result) {
            return false;
        }
    }
    return true
}

function restoreState(mCase) {
    items.kenkenModel.get(mCase.gridIndex).mState = mCase.isInitial ? "initial" : "default"
}

function dataToImageSource(data) {
    var imageName = "";

    for(var i = 0 ; i < symbols.length ; ++ i) {
        if(symbols[i].text == data) {
            imageName = url + symbols[i].imgName;
            break;
        }
    }

    return imageName;
}

function onKeyPressed(event) {
    var keyValue = -1;
    switch(event.key)
    {
    case Qt.Key_1:
        keyValue = 0;
        break;
    case Qt.Key_2:
        keyValue = 1;
        break;
    case Qt.Key_3:
        keyValue = 2;
        break;
    case Qt.Key_4:
        keyValue = 3;
        break;
    case Qt.Key_5:
        keyValue = 4;
        break;
    case Qt.Key_6:
        keyValue = 5;
        break;
    case Qt.Key_7:
        keyValue = 6;
        break;
    case Qt.Key_8:
        keyValue = 7;
        break;
    case Qt.Key_9:
        keyValue = 8;
        break;
    }
    if(keyValue >= 0 && keyValue < items.availablePiecesModel.model.count) {
        items.availablePiecesModel.view.currentIndex = keyValue;
        event.accepted=true;
    }
}
