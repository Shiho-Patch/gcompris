/* GCompris - TokenBarQuantities.qml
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
    id: tokenBar
    property bool   draggable: true
    property bool   shakeable: false
    property alias  shaking: anim.running
    property int    value: 1
    property alias  barColumn: barColumn
    property alias  animState:  tokAnim.state
    property bool   upsideDown: false
    width:  mainArea.tokenSize
    height: mainArea.tokenSize * mainArea.mainBase
    anchors.margins: 0
    color: "transparent"
    radius: 3

    function stopAnim() {
        tokAnim.state = ""
        if (tokenBar.value < mainArea.mainBase)
            tokenBar.value++
        if (items.nbDigits > 1) {   // if more than one digit, trigger holback
            if (tokenBar.value === mainArea.mainBase) {
                tokenBar.value = 0
                items.dropBoard.tokTab.animState = "holdback"
            }
        }
    }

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
        y: tokenBar.height + 5 + items.tokenBoard.tokPannel.theTok.y
        color: items.tokenBoard.tokPannel.theTok.color
        visible: false
        opacity: 0.0
        draggable: false
        anchors.fill: undefined

        states: [
            State {
                name: "holdback"
                PropertyChanges {
                    target: tokAnim
                    y: tokenBar.height - ((tokenBar.value + 1) * mainArea.tokenSize)      // Transition will end here
                    opacity: 1.0
                    visible: true
                }
            },
            State {
                name: "addOne"
                PropertyChanges {
                    target: tokAnim
                    x: 2 * mainArea.tokenSize
                    y: tokenBar.height - ((tokenBar.value + 1) * mainArea.tokenSize)      // Transition will end here
                    rotation: 0
                    opacity: 1.0
                    visible: true
                }
            },
            State {
                name: "remove"
                PropertyChanges {
                    target: repeatTok.itemAt(tokenBar.value-1)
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
                        tokAnim.x = 2 * mainArea.tokenSize
                        tokAnim.y = tokenBar.height + 5 + items.tokenBoard.tokPannel.theTok.y
                        tokAnim.scale = items.tokenBoard.boardScale
                        tokAnim.opacity = 0.8
                        tokAnim.visible = true
                    }
                }
                SequentialAnimation {
                    alwaysRunToEnd: true
                    NumberAnimation { properties: "x,y,opacity,scale"; easing.type: Easing.OutCubic; duration: 500 }
                    ScriptAction { script: { stopAnim() } }
                }
            },
            Transition {
                to: "addOne"
                reversible: false
                // Set properties before animation starts
                ScriptAction {
                    script: {
                        tokAnim.x = tokenBar.mapFromItem(items.tokenBoard.tokPannel.theTok, 0, 0).x
                        tokAnim.y = tokenBar.mapFromItem(items.tokenBoard.tokPannel.theTok, 0, 0).y
                        tokAnim.rotation = items.tokenBoard.tokPannel.theTok.rotation
                        tokAnim.opacity = 0.5
                        tokAnim.visible = true
                    }
                }
                SequentialAnimation {
                    alwaysRunToEnd: true
                    NumberAnimation { properties: "x,y,opacity,rotation"; easing.type: Easing.OutCubic; duration: 200 }
                    ScriptAction { script: { stopAnim() } }
                }
            },
            Transition {
                to: "remove"
                reversible: false
                SequentialAnimation {
                    alwaysRunToEnd: true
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

    // Drag or click in tokenbar
    MouseArea {
        id: dragArea
        anchors.fill: (tokenBar.draggable) ? parent : undefined
        drag.target: (tokenBar.draggable) ? parent : undefined
        drag.axis: Drag.XAndYAxis
        drag.smoothed: false
        onReleased: parent.Drag.drop()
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
