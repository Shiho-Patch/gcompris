/* GCompris - ActivityInfo.qml
 *
 * SPDX-FileCopyrightText: 2022 Aastha Chauhan <aastha.chauhan01@gmail.com>
 *
 * Authors:
 *   Aastha Chauhan <aastha.chauhan01@gmail.com>
 *   SPDX-License-Identifier: GPL-3.0-or-later
 */
import GCompris 1.0

ActivityInfo {
  name: "comparator/Comparator.qml"
  difficulty: 2
  icon: "comparator/comparator.svg"
  author: "Aastha Chauhan &lt;aastha.chauhan01@gmail.com&gt;"
  //: Activity title
  title: qsTr("Compare numbers")
  //: Help title
  description: qsTr("A list of numbers are displayed two by two. Select the correct comparison sign for each pair. Is the first number lower, greater or equal to the second one?")
  //intro: "Select the correct comparator sign for each pair of numbers in the list."
  //: Help goal
  goal: ""
  //: Help prerequisite
  prerequisite: ""
  //: Help manual
  manual: ""
  credit: ""
  section: "math numeration"
  createdInVersion: 30000
  levels: "1,2,3,4,5,6"
}
