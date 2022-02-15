/* GCompris - TokenBarNumbers.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   This program is free software; you can redistribute it and/or modify
 *   it under the terms of the GNU General Public License as published by
 *   the Free Software Foundation; either version 3 of the License, or
 *   (at your option) any later version.
 *
 *   This program is distributed in the hope that it will be useful,
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *   GNU General Public License for more details.
 *
 *   You should have received a copy of the GNU General Public License
 *   along with this program; if not, see <https://www.gnu.org/licenses/>.
 */
import QtQuick 2.9
import "montessori_numbers.js" as Activity

Rectangle {
    id: tokenbar
    property bool   draggable: true
    property bool   droppable: true
    property int    value:  1
    property alias  barcolumn: barcolumn
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainbase
    anchors.margins: 0
    color: "#88888888"
    radius: 3

    Column {            // A Tokenbar is a column ok Tokens
        id: barcolumn
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: tokenbar.value
            TokenNumbers {
                idx: index
                color: ((tokenbar.value - index) % 2) ? Activity.colorEven : Activity.colorOdd
                draggable: !tokenbar.draggable
            }
        }
    }

    // Drag tokenbar
    MouseArea {
        id: dragArea
        anchors.fill: (tokenbar.draggable) ? parent : undefined
        drag.target: (tokenbar.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "droptab" ]
    Drag.hotSpot {
        x: tokenbar.width / 2
        y: tokenbar.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: tokenbar.Drag.active
            PropertyChanges { target: tokenbar; x: x; y: y; z: 100 }
        }
    ]

    // Drop into tokenbar
//    DropArea {
//        id: dropbar
//        anchors.fill: (droppable) ? parent : undefined      // Active if droppable
//        keys: [ "dropbar" ]
//    }
}
