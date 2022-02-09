/* GCompris - Tokenbar.qml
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
import GCompris 1.0

import "../../core"
import "quantities.js" as Activity

Rectangle {
    id: tokenbar
    property bool   draggable: true
    property bool   droppable: true
    property int    value: 1
    property alias  barcolumn: barcolumn
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainbase
    anchors.margins: 0
    color: "#88888888"
    radius: 3

    function addToBar() {
        tokenbar.value++
        if (tokenbar.value === mainArea.mainbase ) {    // if tokenbar is full add one to tokentab
            tokenbar.value = 0                          // reset tokenbar
            items.dropBoard.ttab.animState = "holdback" // Start animation. One tokenbar added to tokentab when finished
        }
    }

    // Drop into tokenbar
    DropArea {
        id: dropbar
        anchors.fill: (droppable) ? parent : undefined
        keys: [ "dropbar" ]
        Rectangle {
            id: dropbarIndicator
            anchors.fill: parent
            color: Activity.colorodd
            opacity: dropbar.containsDrag ? 1.0 : 0.
        }
        onDropped: {
            if (drop.source.parent.parent === tokenbar) {       // Self adding forbidden
                drop.accepted = false
            } else if (tokenbar.value < mainArea.mainbase) {
                addToBar()
            }
            Activity.checkresult()
        }
    }

    Column {
        id: barcolumn
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: tokenbar.value
            Token {
                idx: index
                color: ((tokenbar.value - index) % 2) ? Activity.coloreven : Activity.colorodd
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
        onClicked: {
            items.dropBoard.ttab.addToTab()
            Activity.checkresult()
        }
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
            PropertyChanges { target: tokenbar; x: x; y: y }
        }
    ]
}
