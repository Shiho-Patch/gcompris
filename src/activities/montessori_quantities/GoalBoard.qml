/* GCompris - GoalBoard.qml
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
    id: goalBoard
    property alias card1: card1
    property alias card2: card2
    property alias card3: card3
    anchors.horizontalCenter: parent.horizontalCenter
    height: 4 * mainArea.tokenSize
    width: mainArea.width / 2
    radius: 10
    color: Activity.boardColor

    // Display goal with 3 cards
    Row {
        spacing: 10
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        CardQuantities { id: card1; value: 0; txtcolor: "red" }
        CardQuantities { id: card2; value: 2; txtcolor: "blue" }
        CardQuantities { id: card3; value: 5; txtcolor: "green" }
    }
}
