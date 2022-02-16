/* GCompris - TokenBarQuantities.qml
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
import "montessori_quantities.js" as Activity

Rectangle {
    id: tokenBar
    property bool   draggable: true
    property bool   droppable: true
    property bool   shakeable: false
    property alias  shaking: anim.running
    property int    value: 1
    property alias  barColumn: barColumn
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainbase
    anchors.margins: 0
    color: "transparent"
    radius: 3

    function addToBar() {
        tokenBar.value++
        if (tokenBar.value >= mainArea.mainbase ) {    // if tokenBar is full add one to tokenTab
            tokenBar.value = 0                          // reset tokenBar
            items.dropBoard.ttab.animState = "holdback" // Start animation. One tokenBar added to tokenTab when finished
        }
    }

    // Drop into tokenbar
//    DropArea {
//        id: dropBar
//        anchors.fill: (droppable) ? parent : undefined
//        keys: [ "dropBar" ]
//        Rectangle {
//            id: dropBarIndicator
//            anchors.fill: parent
//            color: Activity.colorHover
//            opacity: dropBar.containsDrag ? 0.7 : 0.
//        }
//        onDropped: {
//            if (drop.source.parent.parent === tokenBar) {       // Self adding forbidden
//                drop.accepted = false
//            } else if (tokenBar.value < mainArea.mainbase) {
//                addToBar()
//            }
//        }
//    }

    Column {
        id: barColumn
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: tokenBar.value
            TokenQuantities {
                idx: index
                color: ((tokenBar.value - index) % 2) ? Activity.colorEven : Activity.colorOdd
                draggable: !tokenBar.draggable
            }
        }
    }

    // Drag or clic in tokenbar
    MouseArea {
        id: dragArea
        anchors.fill: (tokenBar.draggable) ? parent : undefined
        drag.target: (tokenBar.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
        onClicked: {
            if (shakeable)
                items.tokenBoard.switchDigit(2)
        }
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
            PropertyChanges { target: tokenBar; x: x; y: y }
        }
    ]

    SwingAnimation {
        id: anim
        target: barColumn
        amplitude: 5
    }
}
