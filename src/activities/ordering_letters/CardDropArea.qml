/* GCompris - CardDropArea.qml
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
 *
 * Based on : listviewdragitem
 *   An example of reordering items in a ListView via drag'n'drop.
 *   Author: Aurélien Gâteau
 *   License: BSD
 *   https://agateau.com/2016/reordering-a-listview-via-dragndrop-1/
 *   https://github.com/agateau/listviewdragitem/tree/1-base
 */
import QtQuick 2.9

DropArea {
    id: root
    property int dropIndex

    Rectangle {
        id: dropIndicator
        anchors {
            top: parent.top
            bottom: parent.bottom
            horizontalCenter: parent.horizontalCenter
        }
        width: 6
        radius: 3
        opacity: root.containsDrag ? 1.0 : 0.0
        color: "#b98a1c"
    }
}
