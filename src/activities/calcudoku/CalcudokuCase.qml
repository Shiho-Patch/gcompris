/* GCompris - CalcudokuCase.qml
 *
 * SPDX-FileCopyrightText: 2023 Johnny Jazeix <jazeix@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.12
import "calcudoku.js" as Activity
import GCompris 1.0
import "../../core"


Rectangle {
    id: mCase
    property string text
    property bool isInitial
    property string operator
    property string result
    property int gridIndex
    property bool topWallVisible
    property bool leftWallVisible
    property bool rightWallVisible
    property bool bottomWallVisible

    property int gridLineSize: Math.round(2 * ApplicationInfo.ratio)
    property int cageLineSize: Math.round(3 * ApplicationInfo.ratio)

    signal stop

    Component.onCompleted: {
        activity.stop.connect(stop);
    }

    onStop: {
        restoreColorTimer.stop();
    }

    Image {
        id: imageId
        source: Activity.dataToImageSource(mCase.text)
        sourceSize.height: parent.height
        width: 3 * parent.width / 4
        height: width
        anchors.centerIn: parent
    }
    GCText {
        id: resultOperator
        text: mCase.result + " " + mCase.operator
        width: parent.width / 3
        height: width
        fontSizeMode: Text.Fit
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
    }
    Rectangle {
        id: topWall
        color: topWallVisible ? "#2a2a2a" : "#808080"
        height: topWallVisible ? cageLineSize : gridLineSize
        width: topWallVisible ? parent.width + cageLineSize : parent.width - cageLineSize
        anchors.verticalCenter: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
    }
    Rectangle {
        id: leftWall
        color: leftWallVisible ? "#2a2a2a" : "#808080"
        width: leftWallVisible ? cageLineSize : gridLineSize
        height: leftWallVisible ? parent.height + cageLineSize : parent.height - cageLineSize
        anchors.horizontalCenter: parent.left
        anchors.verticalCenter: parent.verticalCenter
    }
    Rectangle {
        id: rightWall
        color: rightWallVisible ? "#2a2a2a" : "#808080"
        width: rightWallVisible ? cageLineSize : gridLineSize
        height: rightWallVisible ? parent.height + cageLineSize : parent.height - cageLineSize
        anchors.horizontalCenter: parent.right
        anchors.verticalCenter: parent.verticalCenter
    }
    Rectangle {
        id: bottomWall
        color: bottomWallVisible ? "#2a2a2a" : "#808080"
        height: bottomWallVisible ? cageLineSize : gridLineSize
        width: bottomWallVisible ? parent.width + cageLineSize : parent.width - cageLineSize
        anchors.verticalCenter: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
    }

    states: [
        State {
            name: "default"
            PropertyChanges {
                target: mCase
                color: "#33333333"
            }
        },
        State {
            name: "error"
            PropertyChanges {
                target: mCase
                color: "#AAEE1111"
            }
            PropertyChanges {
                target: restoreColorTimer
                running: true
           }
        },
        State {
            name: "hovered"
            PropertyChanges {
                target: mCase
                color: "#EE1111EE"
            }
        },
        State {
            name: "initial"
            PropertyChanges {
                target: mCase
                color: "#AA996699"
            }
        }
    ]

    Timer {
        id: restoreColorTimer
        interval: 1500
        repeat: false
        onTriggered: {
            Activity.restoreState(mCase)
        }
    }
}
