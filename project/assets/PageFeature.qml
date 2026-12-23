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
import bb.system 1.0

import qapps.library 1.0

import "Common.js" as CommonJs

Page {

    titleBar: TitleBar {
        dismissAction: ActionItem {
            title: Qt.en?"Skip":qsTr("跳过")
            onTriggered: {
                // cancel code
                Qt.navigationPane_1.pop();
            }
        }
        
        attachedObjects: [
            SystemToast {
                id: idToastNameExists
                body: qsTr("Folder name already exists. \nPlease use a different name.")
                icon: "asset:///img/ic_info.png"
                position: SystemUiPosition.BottomCenter
            },
            SystemToast {
                id: idToastSaveFail
                body: qsTr("Save folder failed. Please re-open this app and try again.")
                icon: "asset:///img/ic_info.png"
                position: SystemUiPosition.BottomCenter
            }
        ]
    
    }
    
    Container { // 总体
                
                ListView {
                    rootIndexPath: [ 0 ]
                    dataModel: XmlDataModel {
                        source: "model/feature_model.xml"
                    }

                    listItemComponents: [

                        ListItemComponent {
                            type: "item"

                            Container {

                                ImageView {
                                    imageSource: "asset:///img/" + ListItemData.title
                            scalingMethod: ScalingMethod.AspectFit

                        }
                            }

                        }
                    ]
                    layout: StackListLayout {
                        orientation: LayoutOrientation.LeftToRight
                        headerMode: ListHeaderMode.None
                    }

                    snapMode: SnapMode.LeadingEdge
                    flickMode: FlickMode.SingleItem
                    scrollIndicatorMode: ScrollIndicatorMode.ProportionalBar
                    stickToEdgePolicy: ListViewStickToEdgePolicy.BeginningThenEnd
                    layoutProperties: StackLayoutProperties {
                    }

                    scrollRole: ScrollRole.None
                }
                


    }

    onCreationCompleted: {
    }
    actionBarVisibility: ChromeVisibility.Hidden

}
