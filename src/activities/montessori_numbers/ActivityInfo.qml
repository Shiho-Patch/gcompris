/* GCompris - ActivityInfo.qml
 *
 * Copyright (C) 2022 Bruno ANSELME <be.root@free.fr>
 *
 * Authors:
 *   Bruno Anselme <be.root@free.fr>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

ActivityInfo {
    name: "montessori_numbers/MontessoriNumbers.qml"
    difficulty: 1
    icon: "montessori_numbers/be.root.svg"
    author: "Bruno ANSELME &lt;be.root@free.fr&gt;"
    //: Activity title
    title: "Montessori numbers"
    //: Help title
    description: qsTr("Find the numbers of tokens displayed.")
    //intro: "put here in comment the text for the intro voice"
    //: Help goal
    goal:  qsTr("Find the numbers of tokens displayed. Click on a card number, put this number in the empty card above.")
    //: Help prerequisite
    prerequisite: ""
    //: Help manual
    manual:   qsTr("Find the number of tokens.") + ("<br>")
    credit: ""
    section: "math numeration"
    createdInVersion: 30000
    levels: "1,2,3,4,5,6,7,8,9,10,11,12,13"
}
