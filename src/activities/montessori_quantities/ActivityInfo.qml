/* GCompris - ActivityInfo.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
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
    name: "montessori_quantities/MontessoriQuantities.qml"
    difficulty: 1
    icon: "montessori_quantities/be.root.svg"
    author: "Bruno ANSELME &lt;be.root@free.fr&gt;"
    //: Activity title
    title: "Montessori quantities"
    //: Help title
    description: qsTr("Montessori quantities activity.")
    //intro: "put here in comment the text for the intro voice"
    //: Help goal
    goal: ""
    //: Help prerequisite
    prerequisite: ""
    //: Help manual
    manual:   qsTr("Find the right number of tokens.") + ("<br>") +
              ("<ul><li>") +
              qsTr("Click on a token or a group of tokens and place them in the boxes above to get the number displayed.") +
              ("</li></ul>")
    credit: ""
    section: "math numeration"
    createdInVersion: 10000
    levels: "1,2,3,4,5"
}
