/* GCompris - CardsBoard.qml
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
import "montessori_numbers.js" as Activity
import "qrc:/gcompris/src/core/core.js" as Core

Rectangle {
    id: cardsBoard
    property int    value: 1
    width: childrenRect.width
    height: childrenRect.height
    anchors.horizontalCenter: parent.horizontalCenter
    color: "transparent"

    property int selectorItemSize: Core.fitItems(cardsBoard.width - mainArea.itemsMargin, cardsBoard.height - mainArea.itemsMargin, selector.count)

    ListView {
        id: selector
        model: mainArea.mainBase
        width: (mainArea.mainBase * 2 * mainArea.tokenSize) + ((mainArea.mainBase - 1) * spacing)
        height: 3 * mainArea.tokenSize
        contentHeight: cardsBoard.selectorItemSize
        contentWidth: cardsBoard.selectorItemSize
        spacing: 10
        orientation: ListView.Horizontal
        interactive: false
        currentIndex: -1

        highlightFollowsCurrentItem: true
        highlight: Rectangle {
            color: "red"
            border.width: 3
            border.color: "black"
            opacity: 0.6
            x: selector.currentItem.x;
            visible: false
            Behavior on x { SpringAnimation { spring: 2; damping: 0.2 } }
            Behavior on y { SpringAnimation { spring: 2; damping: 0.2 } }
        }

        delegate: Item {
            id: selectorItem
            width: card.width
            height: card.height
            CardNumber {
                id: card
                value: (items.nbDigits === 1) ? index +1 : index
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

            SequentialAnimation {
                id: anim
                running: selectorItem.iAmSelected
                loops: Animation.Infinite
                alwaysRunToEnd: true
                NumberAnimation {
                    target: card
                    property: "rotation"
                    from: 0; to: 10
                    duration: 200
                    easing.type: Easing.OutQuad
                }
                NumberAnimation {
                    target: card
                    property: "rotation"
                    from: 10; to: -10
                    duration: 400
                    easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: card
                    property: "rotation"
                    from: -10; to: 0
                    duration: 200
                    easing.type: Easing.InQuad
                }
            }

            Behavior on scale { NumberAnimation { duration: 70 } }
            MouseArea {
                id: mouseArea
                anchors.fill: card
                hoverEnabled: true
                onClicked: selector.selectCurrentCell(index)
            }
        }

        function selectCurrentCell(idx) {
            items.selectedItem = idx
            selector.currentIndex = idx
            Activity.playLetter(idx.toString())

        }
    }
    Component.onCompleted: {
        items.selectedItem = -1
        selector.currentIndex = -1
    }
}
