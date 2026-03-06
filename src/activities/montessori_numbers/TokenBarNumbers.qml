/* GCompris - TokenBarNumbers.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import "montessori_numbers.js" as Activity

Rectangle {
    id: tokenBar
    property bool   draggable: true
    property bool   droppable: true
    property int    value:  1
    property alias  barcolumn: barcolumn
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainBase
    anchors.margins: 0
    color: "#88888888"
    radius: 3

    Column {            // A Tokenbar is a column ok Tokens
        id: barcolumn
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: tokenBar.value
            TokenNumbers {
                idx: index
                color: ((tokenBar.value - index) % 2) ? Activity.colorEven : Activity.colorOdd
                draggable: !tokenBar.draggable
            }
        }
    }

    // Drag tokenBar
    MouseArea {
        id: dragArea
        anchors.fill: (tokenBar.draggable) ? parent : undefined
        drag.target: (tokenBar.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "droptab" ]
    Drag.hotSpot {
        x: tokenBar.width / 2
        y: tokenBar.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: tokenBar.Drag.active
            PropertyChanges {
                target: tokenBar;
                x: x;
                y: y;
                z: 100
            }
        }
    ]
}
