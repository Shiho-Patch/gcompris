/* GCompris - TokenTabNumbers.qml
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
    id: tokentab
    property bool   draggable: true
    property bool   droppable: true
    property int    value: 1
    property alias  tabrow: tabrow
    width:  mainArea.tokenSize * mainArea.mainBase
    height: mainArea.tokenSize * mainArea.mainBase
    anchors.margins: 0
    color: "#88888888"
    radius: 3

    Row {               // A Tokentab is a row of Tokenbars
        id: tabrow
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            model: tokentab.value
            TokenBarNumbers {
                value: mainArea.mainBase
                color: "transparent"
                draggable: !tokentab.draggable
                droppable: false
            }
        }
    }

    // Drag tokentab
    Drag.active: dragArea.drag.active
    Drag.keys: [ "dropcub" ]
    Drag.hotSpot {
        x: tokentab.width / 2
        y: tokentab.height / 2
    }

    MouseArea {
        id: dragArea
        anchors.fill: (tokentab.draggable) ? parent : undefined
        drag.target: (tokentab.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }
    states: [
        State {
            name: 'dragged'
            when: tokentab.Drag.active
            PropertyChanges { target: tokentab; x: x; y: y }
        }
    ]

    // Drop into tokentab
    DropArea {
        id: droptab
        anchors.fill: (droppable) ? parent : undefined      // Active if droppable
        keys: [ "droptab" ]
    }
}
