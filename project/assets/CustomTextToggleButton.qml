/* Copyright (c) 2012, 2013  BlackBerry Limited.
 * 
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 * 
 * http://www.apache.org/licenses/LICENSE-2.0
 * 
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import bb.cascades 1.0

Container {
    property alias checked: idToggleButton.checked
    property alias text: idLabel.text
    property alias description: idDescription.text


//Signal void checkedChanged(bool checked)
    signal checkedChangedA(bool checked)

    horizontalAlignment: HorizontalAlignment.Fill

    Container {
        layout: DockLayout {
        
        }
        horizontalAlignment: HorizontalAlignment.Fill
        Label {
            id: idLabel
            verticalAlignment: VerticalAlignment.Center
        
        }
        ToggleButton {
            id: idToggleButton
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Center
            
            onCheckedChanged: {
                checkedChangedA(checked);
            }
        }
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight

        }

        leftPadding: 10.0
        rightPadding: 10.0
        ImageView {
            imageSource: "asset:///img/custom_tip.png"
            verticalAlignment: VerticalAlignment.Center

        }
        Label {
            id: idDescription
            textStyle.fontSize: FontSize.XSmall
            multiline: true
            textStyle.color: Color.DarkGray
            textStyle.fontWeight: FontWeight.W100
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1.0

            }
            verticalAlignment: VerticalAlignment.Center

        }

    }

}