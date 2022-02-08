/* GCompris - ActivityInfo.qml
 *
 * Copyright (C) 2018 Your Name <yy@zz.org>
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, see <https://www.gnu.org/licenses/>.
 */
import GCompris 1.0

ActivityInfo {
    name: "ordering_letters/LettersOrdering.qml"
    difficulty: 1
    icon: "ordering_letters/be.root.svg"
    author: "Bruno ANSELME &lt;be.root@free.fr&gt;"
    //: Activity title
    title: "Letters Ordering"
    //: Help title
    description: ""
    //intro: "put here in comment the text for the intro voice"
    //: Help goal
    goal: qsTr("Reorder letters of this sentence.")
    //: Help prerequisite
    prerequisite: ""
    //: Help manual
    manual:qsTr("Reorder letters of this sentence.") +
           ("<br><br>") +
//           qsTr("<b>Keyboard controls:</b>") + ("<ul><li>") +
//           qsTr("Left and Right arrows: move space character") + ("</li></ul>") +
           qsTr("<b>Mouse controls:</b>") + ("<ul><li>") +
           qsTr("Drag characters with the mouse") + ("</li></ul>")
    credit: ""
    section: "reading words"
    createdInVersion: 10000
}
