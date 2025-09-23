/* GCompris - graduated_line_read.js
 *
 * SPDX-FileCopyrightText: 2023 Bruno ANSELME <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 */
.pragma library
.import QtQuick as Quick
.import core 1.0 as GCompris // for ApplicationInfo
.import "qrc:/gcompris/src/core/core.js" as Core

var numberOfLevel
var items
var activityMode
var maxSolutionSize = 0
var mapToPad = {}       // Maps keyboard charcodes to numPad's indexes to animate graphics from computer's numpad
var exercises = []

function randInt(max) { return Math.floor(Math.random() * max) }

function longInt(val) {     // Format number to string (avoid exponential notation)
    val = Number(val)
    var str = ""
    while (val !== 0) {
        var remainder = val % 10
        str = String(remainder) + str
        val = Math.floor(val / 10)
    }
    if (str === "") str = "0"
    return str
}
// function to validate and adjust the targetNumber
function findNearestLeftTarget(targetNumber,rangeMin,step){
    var stepsFromMin=Math.floor((targetNumber-rangeMin)/step)  //ex : 10-20 target number 13 step 2 = 13-10/2 =1
    var nearestLeft=rangeMin + (stepsFromMin * step)
    return nearestLeft

}

function createExercise(idx, rules, s) {
    var nbSeg = 2
    var step = rules.steps[s]
    var maxOffset = 0

    // we need to handle logic differently for dataType =fixed
    if(rules.dataType==="fixed"){
        // for fixed datatype , fitlimits is always set to true
        nbSeg=Math.floor((rules.rangeMax-rules.rangeMin)/step)+1  // 0-3 , step 1  4  0-1-2-3
        var start =rules.rangeMin

        //get target number and adjust it if needed
        var originalTarget= rules.targetNumber
        var adjustedTarget= findNearestLeftTarget(originalTarget,start,step)

        //ensure adjusted target is within ruler bounds
        // that is adjusted target number > start  and lies between rangeMin and rangeMax

        var maxRulerValue=start+ ((nbSeg-1)*step)
        if(adjustedTarget>maxRulerValue){
            adjustedTarget=findNearestLeftTarget( maxRulerValue,start,step)
        }

        var targetPosition  =(adjustedTarget-start)/step     // 0 -10  step is 1 target:6  6-0/1 =6  index starts at 0->0
        if(targetPosition===0&& nbSeg>2){
            targetPosition=1 // skip start and end
            adjustedTarget=start +step  //move the target to second min if its < start

        } else if(targetPosition===nbSeg-1&& nbSeg>2){
            targetPosition=nbSeg-2
            adjustedTarget=start +((nbSeg-2)*step)  // move the targt to second max , if it exits ruler bounds
        }

        return {
            "solution":targetPosition,
            "step":step,
            "nbSeg":nbSeg,
            "start": start,
            "rangeMin": rules.rangeMin,
            "rangeMax": rules.rangeMax,
            "isFixed": true,
            "originalTarget": originalTarget,
            "adjustedTarget": adjustedTarget
        }
    }else if (rules.dataType==="random"){
        // when datatype is random i.e select random index as questions

        if (rules.fitLimits) {
            nbSeg = Math.floor((rules.rangeMax - rules.rangeMin) / step) + 1 //10-1 /3 =3+1 =4
        } else {
            nbSeg = 1 + rules.displayedRangeLengthMin + randInt(1 + rules.displayedRangeLengthMax - rules.displayedRangeLengthMin)
            maxOffset = rules.rangeMax - (nbSeg * step)
            while (maxOffset < 0) {             // if data is not valid, reduce the number of segment
                nbSeg--
                maxOffset =  rules.rangeMax - (nbSeg * step)
            }
            maxOffset = rules.rangeMax - ((nbSeg - 1) * step)
        }
        if (rules.fitLimits) {
            idx = 1 + (idx % (nbSeg -2 )) // 0 % 4-2  2
        } else {
            idx = randInt(nbSeg - 2) + 1
        }
        var start = rules.rangeMin + randInt(maxOffset)
        return {
            "solution": idx,
            "step": step,
            "nbSeg": nbSeg,
            "start": start,
            "rangeMin": rules.rangeMin,
            "rangeMax": rules.rangeMax
        }
    }
}

function createLevel() {    // Create an array of exercise
    exercises = []
    var levelRules = items.levels[items.currentLevel].rules[0];
    // handling fixed target number questions case
    if(levelRules.dataType==="fixed"){
        var exo =createExercise(0, levelRules,0)   // for fixed datatype we only have one question per level
        exercises.push(exo)
        return
    }

    // case where datatype is random
    for(var s = 0; s < levelRules.steps.length; s++) {
        var nbTicks = Math.floor((levelRules.rangeMax - levelRules.rangeMin) / levelRules.steps[s]) -1
        for(var i = 0; i < nbTicks; i++) {
            var exo = createExercise(i, levelRules, s)
            exercises.push(exo)
        }
    }
}

function buildRuler() {     // Read from exercises with currentSubLevel index
    items.solutionGrad = 0
    items.rulerModel.clear()
    var levelRules = items.levels[items.currentLevel].rules[0]
    var exo   //

    // handle different behavior for fixed vs random datatyope
    if (levelRules.dataType === "fixed") {
        // for fixed questions, no shuffling is required
        exo = exercises[items.currentSubLevel % exercises.length]
    } else {
        // shuffle for random questions
        if (items.currentSubLevel % exercises.length === 0) // if first time or all exercises already done
            Core.shuffle(exercises)                         //    shuffle exercises before restarting
        exo = exercises[items.currentSubLevel % exercises.length]
    }

    var start = exo.start
    var thickStep=Math.floor(exo.rangeMax/10)
    if(thickStep<10)
        thickStep=10
    var i=0
    for(i=0; i<exo.nbSeg; i++){   //Create rulerModel
        var thick=items.segmentThickness
        if(start % thickStep===0 )
            thick = 2 * items.segmentThickness
        if ((i === 0) || (i === exo.nbSeg - 1))
            thick = 3 * items.segmentThickness
        items.rulerModel.append({ "value_": start
                                , "thickness_": thick })
        console.info("values of steps " + exo.nbSeg+ " value of step " + start);
        start += exo.step
    }

    maxSolutionSize = start.toString().length
    var min = (items.orientation === Qt.LeftToRight) ? 0 : items.rulerModel.count -1
    var max = (items.orientation === Qt.LeftToRight) ? items.rulerModel.count -1 : 0
    items.leftLimit.text = longInt(items.rulerModel.get(min).value_)
    items.rightLimit.text = longInt(items.rulerModel.get(max).value_)

    items.solutionGrad = exo.solution
    items.answer = items.rulerModel.get(items.solutionGrad).value_.toString()

    if (activityMode === "number2tick") {
        if (exo.isFixed) {
            // fixed data: randomize cursor, but keep target as answer
            items.solutionGrad = randInt(exo.nbSeg - 2) + 1
            items.answer = exo.adjustedTarget.toString()  // Always the fixed target
        } else {
            // random data: randomize cursor and use that position's value
            items.solutionGrad = randInt(exo.nbSeg - 2) + 1
            items.answer = items.rulerModel.get(items.solutionGrad).value_.toString()
        }
    }
}

function createRuler() {
    var levelRules = items.levels[items.currentLevel].rules[0];
    items.numberOfSubLevel = levelRules.nbOfQuestions
    buildRuler()
    //var title = items.levels[items.currentLevel].title
    items.title = generateTitle()
    // if (!levelRules.fitLimits)
    //     title = title.substr(0, title.length - 1) + " " + qsTr("(variable boundaries)") + title.substr(title.length - 1)
}

function generateTitle() {
    var levelRules = items.levels[items.currentLevel].rules[0];
    var baseTitle = items.levels[items.currentLevel].title;

    if (levelRules.fitLimits) {
        // for fitLimits = true, use the original title
        return baseTitle;
    } else {

        var min = (items.orientation === Qt.LeftToRight) ? 0 : items.rulerModel.count - 1;
        var max = (items.orientation === Qt.LeftToRight) ? items.rulerModel.count - 1 : 0;
        var leftValue = items.rulerModel.get(min).value_;
        var rightValue = items.rulerModel.get(max).value_;

        return qsTr("Numbers to find between left ") + longInt(leftValue) + qsTr(" and right ") + longInt(rightValue);
    }
}

function moveLeft() {
    if (items.score.isWinAnimationPlaying || items.buttonsBlocked)
        return
    if (items.solutionGrad > 1) {
        items.clickSound.play()
        items.solutionGrad--
    }
}

function moveRight() {
    if (items.score.isWinAnimationPlaying || items.buttonsBlocked)
        return
    if (items.solutionGrad < items.rulerModel.count - 2) {
        items.clickSound.play()
        items.solutionGrad++
    }
}

function checkResult() {
    if (items.score.isWinAnimationPlaying || items.buttonsBlocked)
        return
    items.buttonsBlocked = true;
    var success = false;
    switch (activityMode) {
    case "tick2number":
        success = (items.cursor.children[items.solutionGrad].textValue === items.answer)
        break
    case "number2tick":
        success = (items.rulerModel.get(items.solutionGrad).value_.toString() === items.answer)
        if (success)
            items.cursor.children[items.solutionGrad].textValue = items.answer
        break
    }
    items.client.sendToServer(success)
    if (success) {
        items.goodAnswerSound.play();
        items.currentSubLevel ++;
        items.score.playWinAnimation();
    } else {
        items.badAnswerSound.play();
        items.buttonsBlocked = true;
        items.errorRectangle.startAnimation();
    }
}

function start(items_, activityMode_) {
    items = items_;
    activityMode = activityMode_
    items.orientation = (Core.isLeftToRightLocale(GCompris.ApplicationSettings.locale)) ?  Qt.LeftToRight : Qt.RightToLeft
//    items.orientation = Qt.RightToLeft  // Force RightToLeft here
    // Make sure numberOfLevel is initialized before calling Core.getInitialLevel
    numberOfLevel = items.levels.length
    items.currentLevel = Core.getInitialLevel(numberOfLevel)
  // items.title = items.levels[items.currentLevel].title
    initLevel();
}

function stop() {
}

function initLevel() {
    items.errorRectangle.resetState();
    items.buttonsBlocked = false;
    items.currentSubLevel = 0;
    createLevel();
    createRuler();
    items.client.startTiming()      // for server version
 }

function nextLevel() {
    items.score.stopWinAnimation()
    items.currentLevel = Core.getNextLevel(items.currentLevel, numberOfLevel);
    //items.title = items.levels[items.currentLevel].title
    initLevel();
}

function previousLevel() {
    items.score.stopWinAnimation()
    items.currentLevel = Core.getPreviousLevel(items.currentLevel, numberOfLevel);
   // items.title = items.levels[items.currentLevel].title
    initLevel();
}

function nextSubLevel() {
    if(items.currentSubLevel >= items.numberOfSubLevel)
        items.bonus.good("sun");
    else {
        items.buttonsBlocked = false;
        createRuler(); // initLevel();
    }
}

function previousSubLevel() {
    if( --items.currentSubLevel < 0)
        previousLevel();
    else {
        items.buttonsBlocked = false;
        createRuler(); // initLevel();
    }
}

function handleKeys(key) {
    if (items.score.isWinAnimationPlaying || items.buttonsBlocked)
        return
    if (items.orientation === Qt.RightToLeft) {
        switch (key) {
        case Qt.Key_Left:
            key = Qt.Key_Right
            break
        case Qt.Key_Right:
            key = Qt.Key_Left
            break
        }
    }
    switch (key) {
    case Qt.Key_Space:
    case Qt.Key_Return:
    case Qt.Key_Enter:
        if (activityMode === "tick2number") {
            if (items.cursor.children[items.solutionGrad].textValue !== "")
                checkResult()
        } else {
            checkResult()
        }

        break
    case Qt.Key_Left:
        if (activityMode === "number2tick")
            moveLeft()
        break
    case Qt.Key_Right:
        if (activityMode === "number2tick")
            moveRight()
        break
    case Qt.Key_0:
    case Qt.Key_1:
    case Qt.Key_2:
    case Qt.Key_3:
    case Qt.Key_4:
    case Qt.Key_5:
    case Qt.Key_6:
    case Qt.Key_7:
    case Qt.Key_8:
    case Qt.Key_9:
        if (activityMode === "number2tick")
            return
        if (items.cursor.children[items.solutionGrad].textValue.length < maxSolutionSize) {
            items.cursor.children[items.solutionGrad].textValue += key - '0'.charCodeAt(0)
            items.numPad.currentIndex = mapToPad[key]
            items.numPad.currentItem.state = "pressed"
        } else {
            items.smudgeSound.play()
        }

        break
    case Qt.Key_Backspace:
        if (activityMode === "number2tick")
            return
        items.cursor.children[items.solutionGrad].textValue = items.cursor.children[items.solutionGrad].textValue.slice(0, -1)
        items.numPad.currentIndex = mapToPad[key]
        items.numPad.currentItem.state = "pressed"
        break
    case Qt.Key_Delete:
        if (activityMode === "number2tick")
            return
        items.cursor.children[items.solutionGrad].textValue = ""
        items.numPad.currentIndex = mapToPad[key]
        items.numPad.currentItem.state = "pressed"
        break
    }
}

function handleEvents(event) {
    handleKeys(event.key)
}
