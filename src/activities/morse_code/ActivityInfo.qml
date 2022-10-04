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
  difficulty: 3
  icon: "morse_code/morse_code.svg"
  author: "Souradeep Barua &lt;sourad97@gmail.com&gt;, Johnny Jazeix &lt;jazeix@gmail.com&gt;"
  //: Activity title
  title: qsTr("Play with Morse code")
  //: Help title
  description: qsTr("Learn how to decipher and write in Morse code")
  //intro: "Click on Tux and then type Morse code with the help of the instruction"
  //: Help goal
  goal: qsTr("You have to send and receive alphabets and digits from Tux in Morse code.")
  //: Help prerequisite
  prerequisite: qsTr("Knowledge of alphabets and digits")
  //: Help manual
  manual: qsTr("You are either asked to send Tux a message in Morse or convert the Morse message received from Tux to letters. To help you, you can have a look for the corresponding morse code for required alphabet or digit in the translation map.")
  credit: ""
  section: "reading letters"
  createdInVersion: 30000
  levels: "1,2,3"
}
