/* GCompris - ActivityInfo.qml
 *
 * SPDX-FileCopyrightText: 2016 SOURADEEP BARUA <sourad97@gmail.com>
 *
 * Authors:
 *   SOURADEEP BARUA <sourad97@gmail.com>
 *
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

ActivityInfo {
  name: "morse_code/MorseCode.qml"
  difficulty: 1
  icon: "morse_code/morse_code.svg"
  author: "Souradeep Barua &lt;sourad97@gmail.com&gt;, Johnny Jazeix &lt;jazeix@gmail.com&gt;"
  title: qsTr("Morse code")
  description: qsTr("Learn Morse code for alphabets and digits")
  //intro: "Click on Tux and then type morse code with the help of the instruction"
  goal: qsTr("You have to send and receive alphabets and digits from Tux in Morse code.")
  prerequisite: qsTr("Knowledge of alphabets and digits")
  manual: qsTr("When you are asked to send Tux a message in Morse, you have to look for the corresponding morse code for required alphabet or digit. When Tux sends a message in morse, you have to type the corresponding alphabet or digit.")
  credit: ""
  section: "fun"
  createdInVersion: 30000
}
