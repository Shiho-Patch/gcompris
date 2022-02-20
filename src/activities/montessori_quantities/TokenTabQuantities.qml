/* GCompris - TokenTabQuantities.qml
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
    id: tokenTab
    property bool   draggable: true
    property bool   shakeable: false
    property alias  shaking: anim.running
    property int    value: 1
    property alias  tabRow: tabRow
    property alias  animState:  barAnim.state
    width:  mainArea.tokenSize * mainArea.mainbase
    height: mainArea.tokenSize * mainArea.mainbase
    anchors.margins: 0
    color: "transparent"
    radius: 3

    Row {
        id: tabRow
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: repeatBar
            model: tokenTab.value
            TokenBarQuantities {
                value: mainArea.mainbase
                color: "transparent"
                draggable: !tokenTab.draggable
            }
        }
    }

    // Invisible tokenbar. Used for animation
    TokenBarQuantities {
        id: barAnim
        value: mainArea.mainbase
        x: tokenTab.width + items.dropBoard.tbar.barColumn.x
        visible: false
        draggable: false
        anchors.fill: undefined
        states: [
            State {
                name: "holdback"
                PropertyChanges {
                    target: barAnim
                    x: tokenTab.value * mainArea.tokenSize      // Move barAnim to this position
                    visible: true
                }
            },
            State {
                name: "addone"
                PropertyChanges {
                    target: barAnim
                    x: tokenTab.mapFromItem(items.tokenBoard.tbar.theBar.barColumn, 0, 0).x
                    y: tokenTab.mapFromItem(items.tokenBoard.tbar.theBar.barColumn, 0, 0).y
                    scale: items.tokenBoard.boardScale
                    opacity: 0.2
                    visible: true
                }
            },
            State {
                name: "remove"
                PropertyChanges {
                    target: repeatBar.itemAt(repeatBar.count-1)
                    opacity: 0.0
                }
            }
        ]
        // Animation sequence for holdback
        transitions: [
            Transition {
                to: "holdback"
                reversible: false
                SequentialAnimation {
                    NumberAnimation { properties: "x,y,opacity,scale"; duration: 500 }
                    ScriptAction {
                        script: {
                            tokenTab.value++
                            barAnim.state = ""                      // Stop animation. barAnim invisible again
                            if (tokenTab.value === mainArea.mainbase) {
                                tokenTab.value = 0
                                items.dropBoard.tcub.animState = "holdback" // Start animation. One tokentab added to tokencub when finished
                            }
                        }
                    }
                }
            },
            Transition {
                to: "addone"
                reversible: false
                SequentialAnimation {
                    SmoothedAnimation { properties: "x,y,opacity,scale"; duration: 0 }    // Mysterious line...
                    ScriptAction { script: {
                            barAnim.state = "holdback"                      // Stop animation. barAnim invisible again
                        }
                    }
                }
            },
            Transition {
                to: "remove"
                reversible: false
                SequentialAnimation {
                    NumberAnimation { properties: "opacity"; duration: 500 }
                    ScriptAction { script: {
                            if (tokenTab.value > 0)
                                tokenTab.value--
                            barAnim.state = ""
                        }
                    }
                }
            }
        ]
    }

    // Drag or clic in tokentab
    MouseArea {
        id: dragArea
        anchors.fill: (tokenTab.draggable) ? parent : undefined
        drag.target: (tokenTab.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
        onClicked: {
            if (shakeable)
                items.tokenBoard.switchDigit(3)
        }
    }

    Drag.active: dragArea.drag.active
    Drag.keys: [ "dropcub" ]
    Drag.hotSpot {
        x: tokenTab.width / 2
        y: tokenTab.height / 2
    }

    states: [
        State {
            name: 'dragged'
            when: tokenTab.Drag.active
            PropertyChanges { target: tokenTab; x: x; y: y }
        }
    ]

    SwingAnimation {
        id: anim
        target: tabRow
        amplitude: 3
    }
}
