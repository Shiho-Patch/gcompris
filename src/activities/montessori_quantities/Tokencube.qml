/* GCompris - Tokencube.qml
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
    id: tokencube
    property int    value: mainArea.mainbase
    property bool   droppable: true
    property alias  animState:  tabAnim.state
    width:  1.45 * (mainArea.tokenSize * mainArea.mainbase)
    height: 1.45 * (mainArea.tokenSize * mainArea.mainbase)
    color: "#88888888"
    radius: 3

    function addToCub() {
        if (tokencube.value < mainArea.mainbase)
            tokencube.value++
    }

    // Drop into tokencub
    DropArea {
        id: dropcub
        anchors.fill: (droppable) ? parent : undefined
        keys: [ "dropcub" ]
        Rectangle {
            id: dropcubIndicator
            anchors.fill: parent
            color: Activity.colorodd
            opacity: dropcub.containsDrag ? 1.0 : 0.
        }
        onDropped: {
            if (drop.source.parent.parent === tokencube) {          // Self adding forbidden
                drop.accepted = false
            } else {
                addToCub()
            }
            Activity.checkresult()
        }
    }

    Row {
        id: cubrow
        spacing: (mainArea.tokenSize / 2) - (mainArea.tokenSize * mainArea.mainbase)    // Negative spacing to overlap
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: cube
            model: tokencube.value
            Tokentab {
                value: mainArea.mainbase
                droppable: false
                y: -(mainArea.tokenSize / 2) * index
                color: "transparent"
            }
        }
    }

    // Invisible tokentab. Used for animation when tokentab is full
    Tokentab {
        id: tabAnim
        value: mainArea.mainbase
        x: tokencube.width + items.dropBoard.ttab.tabrow.x
        y: tokencube.height - items.dropBoard.ttab.height
        z: 100
        visible: false
        draggable: false
        droppable: false
        anchors.fill: undefined
        states: [
            State {                 // On state changed, animation starts
                name: "holdback"
                PropertyChanges { target: transit; enabled: false}
                PropertyChanges {
                    target: tabAnim
                    x: (mainArea.tokenSize / 2) * (cube.count)
                    y:  (tokencube.height - items.dropBoard.ttab.height) - ((mainArea.tokenSize / 2) * (cube.count))
                    visible: true
                }
            }
        ]
        // Animation sequence for holdback
        transitions: Transition {
            id: transit
            reversible: true
            SequentialAnimation {
                NumberAnimation { properties: "x,y"; easing.type: Easing.InOutQuad; duration: 1000 }
                ScriptAction { script: {
                        addToCub()                          // Add one tokentab to tokencub
                        tabAnim.state = ""                      // Stop animation. tabAnim invisible again
                        Activity.checkresult()
                    }
                }
            }
        }
    }
}
