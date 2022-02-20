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
    property bool   shakeable: false
    property alias  shaking: anim.running
    property int    value: 1
    property alias  barColumn: barColumn
    property alias  animState:  tokAnim.state
    property bool   upsideDown: false
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainbase
    anchors.margins: 0
    color: "transparent"
    radius: 3

    Column {
        id: barColumn
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        rotation: (upsideDown) ? 180 : 0
        Repeater {
            id: repeatTok
            model: tokenBar.value
            TokenQuantities {
                idx: index
                color: ((index % 2 === 0) !== upsideDown) ? Activity.colorOdd : Activity.colorEven  // this evaluation is an XOR
                draggable: !tokenBar.draggable
            }
        }
    }

    // Invisible token. Used for animation
    TokenQuantities {
        id: tokAnim
        x: 2 * mainArea.tokenSize
        y: tokenBar.height + 5 + items.tokenBoard.ttok.theTok.y
        color: items.tokenBoard.ttok.theTok.color
        visible: false
        opacity: 0.0
        draggable: false
        anchors.fill: undefined

        states: [
            State {
                name: "holdback"
                PropertyChanges {
                    target: tokAnim
                    y: tokenBar.height - ((tokenBar.value + 1) * mainArea.tokenSize)      // Move tokAnim to this position
                    opacity: 1.0
                    visible: true
                }
            },
            State {
                name: "addone"
                PropertyChanges {
                    target: tokAnim
                    x: tokenBar.mapFromItem(items.tokenBoard.ttok.theTok, 0, 0).x - (2 * mainArea.tokenSize)
                    y: tokenBar.height - ((tokenBar.value + 1) * mainArea.tokenSize)
                    scale: items.tokenBoard.boardScale
                    opacity: 0.8
                    visible: true
                }
            },
            State {
                name: "remove"
                PropertyChanges {
                    target: repeatTok.itemAt(tokenBar.value-1)
//                    target: repeatTok.itemAt(0)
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
                    alwaysRunToEnd: true
                    NumberAnimation { properties: "x,y,opacity,scale"; duration: 200 }
                    ScriptAction {
                        script: {
                            tokenBar.value++
                            tokAnim.state = ""                      // Stop animation. barAnim invisible again
                            if (tokenBar.value === mainArea.mainbase) {
                                tokenBar.value = 0
                                items.dropBoard.ttab.animState = "holdback" // Start animation. One tokentab added to tokencub when finished
                            }
                        }
                    }
                }
            },
            Transition {
                to: "addone"
                reversible: false
                SequentialAnimation {
                    alwaysRunToEnd: true
                    SmoothedAnimation { properties: "x,y,opacity,scale"; duration: 300 }    // Mysterious line...
                    ScriptAction {
                        script: {
                            tokAnim.state = "holdback"                      // Stop animation. barAnim invisible again
                        }
                    }
                }
            },
            Transition {
                to: "remove"
                reversible: false
                SequentialAnimation {
                    NumberAnimation { properties: "opacity"; duration: 500 }
                    ScriptAction {
                        script: {
                            if (tokenBar.value > 0)
                                tokenBar.value--
                            tokAnim.state = ""
                        }
                    }
                }
            }
        ]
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
