/* GCompris - Cardnumber.qml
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

import "../../core"
import "numbers.js" as Activity

Rectangle {
    id: cardnum
    property int    value: -1
    property bool   draggable: false
    property bool   droppable: false
    property int    nbdigit: 1
    width: nbdigit * 2 * mainArea.tokenSize
    height: 3 * mainArea.tokenSize
    color: "white"
    border.color: "black"
    border.width: mainArea.tokenSize / 10
    radius: 8

    GCText {
        id: cardtext
        anchors.centerIn: parent
        text: (value == -1) ? "" : value
        color: "black"
        fontSize: mediumSize
    }

    // Drag cardnum
    MouseArea {
        id: dragArea
        anchors.fill: (cardnum.draggable) ? parent : undefined
        drag.target: parent
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "dropcard" ]
    Drag.hotSpot {
        x: cardnum.width / 2
        y: cardnum.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: cardnum.Drag.active
            PropertyChanges { target: cardnum; x: x; y: y; z: 100 }
        }
    ]

    // Drop into cardnum
    DropArea {
        id: dropcard
        anchors.fill: (cardnum.droppable) ? parent : undefined
        keys: [ "dropcard" ]
        Rectangle {
            id: dropCardIndicator
            anchors.fill: parent
            color: "transparent"
            border.color: "black"
            border.width: mainArea.tokenSize / 10
            radius: 8
            states: [
                State {
                    when: dropcard.containsDrag
                    PropertyChanges {
                        target: dropCardIndicator
                        color: "grey"
                    }
                }
            ]
        }
        onDropped: {
            cardnum.value   = drag.source.value
            Activity.playLetter(cardnum.value.toString())
            Activity.checkresult()
        }
    }
}
