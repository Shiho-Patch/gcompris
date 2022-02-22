/* GCompris - TokenCubeQuantities.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick 2.9
import GCompris 1.0

import "../../core"
import "montessori_quantities.js" as Activity

Rectangle {
    id: tokenCub
    property int    value: mainArea.mainBase
    property alias  animState:  tabAnim.state
    width:  1.45 * (mainArea.tokenSize * mainArea.mainBase)
    height: 1.45 * (mainArea.tokenSize * mainArea.mainBase)
    color: Activity.boardColor
    radius: 3

    function stopAnim() {
        tokenCub.value++
        tabAnim.state = ""
        if (tokenCub.value === mainArea.mainBase) {
            tokenCub.value = 0
            // Set behavior here when overflow
        }
    }

    Row {
        id: cubRow
        spacing: (mainArea.tokenSize / 2) - (mainArea.tokenSize * mainArea.mainBase)    // Negative spacing to overlap
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: repeatTab
            model: tokenCub.value
            TokenTabQuantities {
                value: mainArea.mainBase
                y: -(mainArea.tokenSize / 2) * index
                color: "transparent"
            }
        }
    }

    // Invisible tokenTab. Used for animation when tokenTab is full
    TokenTabQuantities {
        id: tabAnim
        value: mainArea.mainBase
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
                name: "addOne"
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
                to: "addOne"
                reversible: false
                // Set properties before animation starts
                ScriptAction {
                    script: {
                        tabAnim.x = tokenCub.mapFromItem(items.tokenBoard.ttab, (items.tokenBoard.ttab.width - (mainArea.mainBase * mainArea.tokenSize))/2, 0).x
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
