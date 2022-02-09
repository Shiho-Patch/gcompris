/* GCompris - Tokentab.qml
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
    id: tokentab
    property bool   draggable: true
    property bool   droppable: true
    property int    value: 1
    property alias  tabrow: tabrow
    property alias  animState:  barAnim.state
    width:  mainArea.tokenSize * mainArea.mainbase
    height: mainArea.tokenSize * mainArea.mainbase
    anchors.margins: 0
    color: "#88888888"
    radius: 3

    function addToTab() {
        tokentab.value++
        if (tokentab.value === mainArea.mainbase ) {    // if tokenbar is full add one to tokentab
            tokentab.value = 0                          // reset tokentab
            items.dropBoard.tcub.animState = "holdback"  // Start animation. One added to tokencube when finished
        }
    }

    // Drop into tokentab
    DropArea {
        id: droptab
        anchors.fill: (droppable) ? parent : undefined
        keys: [ "droptab" ]
        Rectangle {
            id: droptabIndicator
            anchors.fill: parent
            color: Activity.colorodd
            opacity: droptab.containsDrag ? 1.0 : 0.
        }
        onDropped: {
            if (drop.source.parent.parent === tokentab) {       // Self adding forbidden
                drop.accepted = false
            } else if (tokentab.value < mainArea.mainbase) {
                addToTab()
            }
            Activity.checkresult()
        }
    }

    Row {
        id: tabrow
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            model: tokentab.value
            Tokenbar {
                value: mainArea.mainbase
                color: "transparent"
                draggable: !tokentab.draggable
                droppable: false
            }
        }
    }

    // Invisible tokenbar. Used for animation when tokenbar is full
    Tokenbar {
        id: barAnim
        value: mainArea.mainbase
        x: tokentab.width + items.dropBoard.tbar.barcolumn.x
        visible: false
        draggable: false
        droppable: false
        anchors.fill: undefined
        states: [
            State {                 // On state changed, animation starts
                name: "holdback"
                PropertyChanges { target: transit; enabled: false}
                PropertyChanges {
                    target: barAnim
                    x: tokentab.value * mainArea.tokenSize      // Move barAnim to this position
                    visible: true
                }
            }
        ]
        // Animation sequence for holdback
        transitions: Transition {
            id: transit
            reversible: true
            SequentialAnimation {
                SmoothedAnimation { properties: "x,y"; duration: 1000 }
                ScriptAction { script: {
                        addToTab()                              // Add tokenbar to tokentab
                        barAnim.state = ""                      // Stop animation. barAnim invisible again
                        if (tokentab.value == mainArea.mainbase) {
                            tokentab.value = 0
                            items.dropBoard.tcub.animState = "holdback" // Start animation. One tokentab added to tokencub when finished
                        }
                        Activity.checkresult()
                    }
                }
            }
        }
    }

    // Drag tokentab
    MouseArea {
        id: dragArea
        anchors.fill: (tokentab.draggable) ? parent : undefined
        drag.target: (tokentab.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
        onClicked: {
            items.dropBoard.tcub.addToCub()
            Activity.checkresult()
        }
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "dropcub" ]
    Drag.hotSpot {
        x: tokentab.width / 2
        y: tokentab.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: tokentab.Drag.active
            PropertyChanges { target: tokentab; x: x; y: y }
        }
    ]
}
