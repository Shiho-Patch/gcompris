/* GCompris - ActivityInfo.qml
 *
 * SPDX-FileCopyrightText: 2025 Bruno Anselme <be.root@free.fr>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import core 1.0

ActivityInfo {
  name: "bingo_subtraction/BingoSubtraction.qml"
  difficulty: 1
  icon: "bingo_addition/be.root.svg"
  author: "Bruno Anselme &lt;be.root@free.fr&gt;"
  //: Activity title
  title: qsTr("Bingo subtraction")
  //: Help title
  description: qsTr("Fill in a row, column or diagonal of the board by clicking on the result of the requested subtractions.")
  //intro: "put here in comment the text for the intro voice"
  //: Help goal
  goal: qsTr("Review of subtractions.")
  //: Help prerequisite
  prerequisite: ""
  //: Help manual
  manual: qsTr("Click on the result of the requested subtraction.") + ("<br>") +
          qsTr("If there is an error, the box is disabled. It can no longer be used to fill in a row or column.")
  credit: ""
  section: "math arithmetic"
  createdInVersion: 250101
  levels: ["1", "2", "3", "4", "5", "6", "7", "8"]
}
