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
    id: tokenCube
    property int    value: mainArea.mainbase
    property alias  animState:  tabAnim.state
    width:  1.45 * (mainArea.tokenSize * mainArea.mainbase)
    height: 1.45 * (mainArea.tokenSize * mainArea.mainbase)
    color: Activity.boardColor
    radius: 3

    Row {
        id: cubRow
        spacing: (mainArea.tokenSize / 2) - (mainArea.tokenSize * mainArea.mainbase)    // Negative spacing to overlap
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: cube
            model: tokenCube.value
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
        x: tokenCube.width + items.dropBoard.ttab.tabRow.x
        y: tokenCube.height - items.dropBoard.ttab.height
        visible: false
        draggable: false
        anchors.fill: undefined

        states: [
            State {
                name: "holdback"
                PropertyChanges {
                    target: tabAnim
                    x: (mainArea.tokenSize / 2) * (cube.count)
                    y:  (tokenCube.height - items.dropBoard.ttab.height) - ((mainArea.tokenSize / 2) * (cube.count))
                    visible: true
                }
            },
            State {
                name: "addone"
                PropertyChanges {
                    target: tabAnim
                    x: tokenCube.mapFromItem(items.tokenBoard.ttab.theTab.tabRow, 0, 0).x
                    y: tokenCube.mapFromItem(items.tokenBoard.ttab.theTab.tabRow, 0, 0).y
                    scale: items.tokenBoard.boardScale
                    opacity: 0.2
                    visible: true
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
                            if (tokenCube.value < mainArea.mainbase)
                                tokenCube.value++
                            tabAnim.state = ""                      // Stop animation. barAnim invisible again
                        }
                    }
                }
            },
            Transition {
                to: "addone"
                reversible: false
                SequentialAnimation {
                    SmoothedAnimation { properties: "x,y,opacity,scale"; duration: 0 }
                    ScriptAction {
                        script: {
                            tabAnim.state = "holdback"                      // Stop animation. barAnim invisible again
                        }
                    }
                }
            }
        ]
    }

}
