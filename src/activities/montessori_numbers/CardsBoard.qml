/* GCompris - CardsBoard.qml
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
import "montessori_numbers.js" as Activity

Rectangle {
    id: cardsBoard
    property int value: 1
    width: childrenRect.width
    height: childrenRect.height
    anchors.horizontalCenter: parent.horizontalCenter
    color: "transparent"

    ListView {
        id: selector
        model: Math.min(mainArea.mainBase, items.rangeMax)
        width: (model * 2 * mainArea.tokenSize) + ((model - 1) * spacing)
        height: 3 * mainArea.tokenSize
        spacing: 10
        orientation: ListView.Horizontal
        interactive: false
        currentIndex: -1

        delegate: Item {
            id: selectorItem
            width: card.width
            height: card.height
            CardNumber {
                id: card
                value: (items.nbDigits === 1) ? index + 1 : index
                color: Activity.colorEven
                z: selectorItem.iAmSelected ? 10 : 1
            }
            readonly property bool iAmSelected: items.selectedItem === index

            states: [
                State {
                    name: "notclicked"
                    when: !selectorItem.iAmSelected && !mouseArea.containsMouse
                    PropertyChanges {
                        target: card
                        scale: 1
                    }
                },
                State {
                    name: "clicked"
                    when: mouseArea.pressed
                    PropertyChanges {
                        target: card
                        scale: 0.9
                    }
                },
                State {
                    name: "hover"
                    when: mouseArea.containsMouse
                    PropertyChanges {
                        target: card
                        scale: 1.1
                    }
                },
                State {
                    name: "selected"
                    when: selectorItem.iAmSelected
                    PropertyChanges {
                        target: card
                        scale: 1.1
                    }
                }
            ]

            SwingAnimation {
                running: selectorItem.iAmSelected
                target: card
            }

            Behavior on scale { NumberAnimation { duration: 70 } }
            MouseArea {
                id: mouseArea
                anchors.fill: card
                hoverEnabled: true
                onClicked: {
                    items.resultBoard.swingAllCards()
                    selector.selectCurrentCell(index)
                }
            }
        }

        function selectCurrentCell(idx) {
            items.selectedItem = idx
            selector.currentIndex = idx
            if (items.nbDigits === 1) idx++     // special case when one digit
            Activity.playLetter(idx.toString())

        }
    }
    Component.onCompleted: {
        items.selectedItem = -1
        selector.currentIndex = -1
    }
}
