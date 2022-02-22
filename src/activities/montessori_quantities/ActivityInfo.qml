/* GCompris - ActivityInfo.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno ANSELME <be.root@free.fr> (Qt Quick native)
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

ActivityInfo {
    name: "montessori_quantities/MontessoriQuantities.qml"
    difficulty: 1
    icon: "montessori_quantities/be.root.svg"
    author: "Bruno ANSELME &lt;be.root@free.fr&gt;"
    //: Activity title
    title: qsTr("Montessori quantities")
    //: Help title
    description: qsTr("Add tokens to reach the number displayed.")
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
    createdInVersion: 30000
    levels: "1,2,3,4,5"
}
