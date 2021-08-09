/* GCompris - ActivityInfo.qml
 *
 * SPDX-FileCopyrightText: 2021 Mariam Fahmy <mariamfahmy66@gmail.com>
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

ActivityInfo {
  name: "mouse_control_action/Mouse_control_action.qml"
  difficulty: 1
  icon: "mouse_control_action/mouse_control_action.svg"
  author: "Mariam Fahmy &lt;mariamfahmy66@gmail.com&gt;"
  //: Activity title
  title: qsTr("Move the mouse or touch the screen.")
  //: Help title
  description: qsTr("Move the mouse or touch the screen to move the blue duck.")
  //intro: "Move the mouse or touch the screen to move the blue duck, or click on one of the 4 ducks to produce sounds."
  //: Help goal
  goal: qsTr("Providing audio-visual feedback when using the mouse to help in discovering its usage for a young kid.")
  //: Help prerequisite
  prerequisite: qsTr("Mouse-manipulation.")
  //: Help manual
  manual: ""
  credit: ""
  section: "computer mouse"
  createdInVersion: 2000
}
