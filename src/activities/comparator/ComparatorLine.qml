/* GCompris - ComparatorLine.qml
*
* SPDX-FileCopyrightText: 2022 Johnny Jazeix <jazeix@gmail.com>
*
* Authors:
*   Johnny Jazeix <jazeix@gmail.com>
*   SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick 2.12
import GCompris 1.0

Rectangle {
    id: comparatorLine
    height: items.sizeOfElement
    width: parent.width
    radius: height / 2

    property int modelIndex
    readonly property bool currentlySelected: modelIndex === items.selectedLine

    color: items.selectedLine == modelIndex ? "lightgrey" : "transparent"
    border.color: "black"

    readonly property string correctAnswerImage: "qrc:/gcompris/src/core/resource/apply.svg"
    readonly property string wrongAnswerImage: "qrc:/gcompris/src/core/resource/cancel.svg"

    readonly property color selectedColor: "blue"
    readonly property color unselectedColor: "#000000"

    Rectangle {
        width: items.sizeOfElement
        height: parent.height
        anchors.right: mathSymbolDisplayText.left
        anchors.rightMargin: items.sizeOfElement / (30 * ApplicationInfo.ratio)
        anchors.left: parent.left
        color: "transparent"
        ComparatorText {
            id: leftHandSideCharDisplay
            anchors.fill: parent
            text: leftHandSide
            color: currentlySelected === true ? selectedColor : unselectedColor
        }
    }

    Rectangle {
        id: mathSymbolDisplayText
        height: items.sizeOfElement
        width: items.sizeOfElement
        anchors.horizontalCenter: parent.horizontalCenter
        color: "transparent"

        ComparatorText {
            color: "black"
            text: " " + symbol + " "
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    Rectangle {
        width: items.sizeOfElement
        height: parent.height
        anchors.left: mathSymbolDisplayText.right
        anchors.leftMargin: items.sizeOfElement / (30 * ApplicationInfo.ratio)
        anchors.right: parent.right
        color: "transparent"
        ComparatorText {
            id: rightHandSideCharDisplay
            anchors.fill: parent
            text: rightHandSide
            color: currentlySelected === true ? selectedColor : unselectedColor
        }
    }

    Image {
        visible: isValidationImageVisible
        sourceSize.width: items.sizeOfElement * 0.95
        source: isCorrectAnswer ? correctAnswerImage : wrongAnswerImage
        anchors {
            left: comparatorLine.right
            leftMargin: 5
            verticalCenter: comparatorLine.verticalCenter
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            items.selectedLine = modelIndex
        }
    }
}
