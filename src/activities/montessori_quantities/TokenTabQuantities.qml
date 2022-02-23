/* GCompris - TokenTabQuantities.qml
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
    id: tokenTab
    property bool   draggable: true
    property bool   shakeable: false
    property alias  shaking: anim.running
    property int    value: 1
    property alias  tabRow: tabRow
    property alias  animState:  barAnim.state
    width:  mainArea.tokenSize * mainArea.mainBase
    height: mainArea.tokenSize * mainArea.mainBase
    anchors.margins: 0
    color: "transparent"
    radius: 3

    function stopAnim() {
        barAnim.state = ""
        if (tokenTab.value < mainArea.mainBase)
            tokenTab.value++
        if (tokenTab.value === mainArea.mainBase) {
            tokenTab.value = 0
            if (items.nbDigits > 2) {   // if more than two digits, trigger holdback
                items.dropBoard.tokCub.animState = "holdback"
            }
        }
    }

    Row {
        id: tabRow
        spacing: 0
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        Repeater {
            id: repeatBar
            model: tokenTab.value
            TokenBarQuantities {
                value: mainArea.mainBase
                color: "transparent"
                draggable: !tokenTab.draggable
            }
        }
    }

    // Invisible tokenbar. Used for animation
    TokenBarQuantities {
        id: barAnim
        value: mainArea.mainBase
        x: tokenTab.width + items.dropBoard.tokBar.barColumn.x
        visible: false
        draggable: false
        anchors.fill: undefined
        states: [
            State {
                name: "holdback"
                PropertyChanges {
                    target: barAnim
                    x: tokenTab.value * mainArea.tokenSize      // Transition will end here
                    visible: true
                }
            },
            State {
                name: "addOne"
                PropertyChanges {
                    target: barAnim
                    x: tokenTab.value * mainArea.tokenSize      // Transition will end here
                    y: 0
                    scale: 1.0
                    rotation: 0
                    opacity: 1.0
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
                // Set properties before animation starts
                ScriptAction {
                    script: {
                        barAnim.x = tokenTab.mapFromItem(items.dropBoard.tokBar, items.dropBoard.tokBar.barColumn.x, 0).x
                        barAnim.y = 0
                    }
                }
                SequentialAnimation {
                    alwaysRunToEnd: true
                    NumberAnimation { properties: "x,y"; easing.type: Easing.OutCubic; duration: 500 }
                    ScriptAction { script: { stopAnim() } }
                }
            },
            Transition {
                to: "addOne"
                reversible: false
                // Set properties before animation starts
                ScriptAction {
                    script: {
                        barAnim.x = tokenTab.mapFromItem(items.tokenBoard.barPannel, (items.tokenBoard.barPannel.width - mainArea.tokenSize)/2, 0).x
                        barAnim.y = tokenTab.mapFromItem(items.tokenBoard.barPannel, 0, items.tokenBoard.barPannel.theBar.y).y
                        barAnim.scale = items.tokenBoard.boardScale
                        barAnim.rotation = items.tokenBoard.barPannel.theBar.barColumn.rotation
                        barAnim.opacity = 0.5
                    }
                }
                SequentialAnimation {
                    alwaysRunToEnd: true
                    NumberAnimation { properties: "x,y,opacity,scale,rotation"; easing.type: Easing.OutCubic; duration: 500 }
                    ScriptAction { script: { stopAnim() } }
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
