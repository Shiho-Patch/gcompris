/* GCompris - TokenQuantities.qml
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
//import "montessori_quantities.js" as Activity

SequentialAnimation {
    id: swing
    property int amplitude: 10
    property var target: undefined
    running: false
    loops: Animation.Infinite
    alwaysRunToEnd: true
    NumberAnimation {
        target: swing.target
        property: "rotation"
        from: 0; to: amplitude
        duration: 200
        easing.type: Easing.OutQuad
    }
    NumberAnimation {
        target: swing.target
        property: "rotation"
        from: amplitude; to: -amplitude
        duration: 400
        easing.type: Easing.InOutQuad
    }
    NumberAnimation {
        target: swing.target
        property: "rotation"
        from: -amplitude; to: 0
        duration: 200
        easing.type: Easing.InQuad
    }
}
