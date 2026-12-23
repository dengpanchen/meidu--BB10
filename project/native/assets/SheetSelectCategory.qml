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

Sheet {
    id: selectCategorySheet

    property variant pgVoice: null // Voice obj

    //    function setPreSelectedCategoryId(preSelectedCategoryId){
    //        var indexPath = preSelectedCategoryId;
    //        idLst.select(indexPath, true);
    //    }

    Page {
        Container {
            ListView {
                rootIndexPath: [1]
                dataModel: XmlDataModel { source: "model/test_model.xml" }

            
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
        actions: [

            ActionItem {
                ActionBar.placement: ActionBarPlacement.OnBar
                title: "New Category"
                onTriggered: {
                    
                    
                }
            }
        ]
        actionBarVisibility: ChromeVisibility.Visible

    }
    

    
    
    
}