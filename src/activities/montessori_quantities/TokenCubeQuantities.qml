/* GCompris - TokenCubeQuantities.qml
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
    id: tokenCub
    property int    value: mainArea.mainbase
    property alias  animState:  tabAnim.state
    width:  1.45 * (mainArea.tokenSize * mainArea.mainbase)
    height: 1.45 * (mainArea.tokenSize * mainArea.mainbase)
    color: Activity.boardColor
    radius: 3

    function stopAnim() {
        tokenCub.value++
        tabAnim.state = ""
        if (tokenCub.value === mainArea.mainbase) {
            tokenCub.value = 0
            // Set behavior here when overflow
        }
    }

    Row {
        id: cubRow
        spacing: (mainArea.tokenSize / 2) - (mainArea.tokenSize * mainArea.mainbase)    // Negative spacing to overlap
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: repeatTab
            model: tokenCub.value
            TokenTabQuantities {
                value: mainArea.mainbase
                y: -(mainArea.tokenSize / 2) * index
                color: "transparent"
            }
        }
    }

    // Invisible tokenTab. Used for animation when tokenTab is full
    TokenTabQuantities {
        id: tabAnim
        value: mainArea.mainbase
        x: tokenCub.width + items.dropBoard.ttab.tabRow.x
        y: tokenCub.height - items.dropBoard.ttab.height
        visible: false
        draggable: false
        anchors.fill: undefined

        states: [
            State {
                name: "holdback"
                PropertyChanges {
                    target: tabAnim
                    x: repeatTab.count * mainArea.tokenSize / 2
//                    y: (tokenCub.height - items.dropBoard.ttab.height) - (repeatTab.count * mainArea.tokenSize / 2) - 1
                    y: (tokenCub.height - items.dropBoard.ttab.height) - tabAnim.x -1
                    visible: true
                }
            },
            State {
                name: "addone"
                PropertyChanges {
                    target: tabAnim
                    x: repeatTab.count * mainArea.tokenSize / 2
//                    y: (tokenCub.height - items.dropBoard.ttab.height) - (repeatTab.count * mainArea.tokenSize / 2) - 1
                    y: (tokenCub.height - items.dropBoard.ttab.height) - tabAnim.x -1
                    scale: 1.0
                    rotation: 0
                    opacity: 1.0
                    visible: true
                }
            },
            State {
                name: "remove"
                PropertyChanges {
                    target: repeatTab.itemAt(tokenCub.value-1)
                    opacity: 0.0
                }
            }
        ]

        // Animation sequence for holdback
        transitions: [
            Transition {
                to: "holdback"
                reversible: false
                // Set properties before animation starts
                ScriptAction {
                    script: {
                        tabAnim.x = tokenCub.mapFromItem(items.dropBoard.ttab, 0, 0).x
                        tabAnim.y = tokenCub.mapFromItem(items.dropBoard.ttab, 0, 0).y
                    }
                }
                SequentialAnimation {
                    alwaysRunToEnd: true
                    NumberAnimation { properties: "x,y,opacity,scale,rotation"; duration: 500 }
                    ScriptAction { script: { stopAnim() } }
                }
            },
            Transition {
                to: "addone"
                reversible: false
                // Set properties before animation starts
                ScriptAction {
                    script: {
                        tabAnim.x = tokenCub.mapFromItem(items.tokenBoard.ttab, (items.tokenBoard.ttab.width - (mainArea.mainbase * mainArea.tokenSize))/2, 0).x
                        tabAnim.y = tokenCub.mapFromItem(items.tokenBoard.ttab, 0, items.tokenBoard.ttab.theTab.y).y
                        tabAnim.scale = items.tokenBoard.boardScale
                        tabAnim.rotation = items.tokenBoard.ttab.theTab.tabRow.rotation
                        tabAnim.opacity = 0.5
                    }
                }
                SequentialAnimation {
                    alwaysRunToEnd: true
                    NumberAnimation { properties: "x,y,opacity,scale,rotation"; duration: 500 }
                    ScriptAction { script: { stopAnim() } }
                }
            },
            Transition {
                to: "remove"
                reversible: false
                SequentialAnimation {
                    NumberAnimation { properties: "opacity"; duration: 500 }
                    ScriptAction {
                        script: {
                            if (tokenCub.value > 0)
                                tokenCub.value--
                            tabAnim.state = ""
                        }
                    }
                }
            }
        ]
    }

}
