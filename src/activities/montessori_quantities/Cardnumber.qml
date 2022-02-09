/* GCompris - Cardnumber.qml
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

Rectangle {
    id: cardnum
    property int value: 0
    property alias txtcolor: txt.color
    property int nbdigit: 1
    width: nbdigit *2 * mainArea.tokenSize
    height: 3 * mainArea.tokenSize
    color: "white"
    border.color: "black"
    border.width: 2
    radius: 8

    GCText {
        id: txt
        anchors.centerIn: parent
        text: value
        fontSize: mediumSize
    }
}
