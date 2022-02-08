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
import "quantities.js" as Activity

Rectangle {
    id: tokenbar
    property bool draggable: true
    property bool droppable: true
    property int value: 1
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainbase
    anchors.margins: 0
    color: "#88888888"
    radius: 3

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
            console.log("Dropped in dropbar : "+dropbar.drag.source)
            if (tokenbar.value < mainArea.mainbase) {
                tokenbar.value++
            }
            Activity.checkresult()
        }
    }

    Column {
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

    // Draganddrop tokenbar
    Drag.active: dragArea.drag.active
    Drag.keys: [ "droptab" ]
    Drag.hotSpot {
        x: tokenbar.width / 2
        y: tokenbar.height / 2
    }

    MouseArea {
        id: dragArea
        anchors.fill: (tokenbar.draggable) ? parent : undefined
        drag.target: (tokenbar.draggable) ? parent : undefined
        // Keep the dragged item at the same Y position.
        drag.axis: Drag.XAndYAxis
        // Disable smoothed so that the Item pixel from where we started the drag remains under the mouse cursor
        drag.smoothed: false
        onReleased: parent.Drag.drop()
    }
    states: [
        State {
            name: 'dragged'
            when: tokenbar.Drag.active
            PropertyChanges { target: tokenbar; x: x; y: y }
        }
    ]
}
