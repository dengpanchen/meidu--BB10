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
import "Common.js" as CommonJs

Container {
    layout: StackLayout {
        orientation: LayoutOrientation.LeftToRight

    }
    
//    background: ListItem.selected || ListItem.active ? Color.create("#AA00A8DF") : Color.Transparent
    
    Container {
        layoutProperties: StackLayoutProperties {
            spaceQuota: 1.0
        }
        verticalAlignment: VerticalAlignment.Center
        StandardListItem {
            imageSource: ListItemData.dir==0 ? "asset:///img/up_level.png"  : ListItemData.dir==1 ? "asset:///img/folder2.png" : ListItemData.flag ? "asset:///img/ic_book_star.png" : "asset:///img/ic_book.png"
            title: (ListItemData.dir==0) ? Qt.en?"Up Folder":"上一层" : ListItemData.name
            description: ListItemData.dir==2 ?  CommonJs.timeSince( ListItemData.lastTime/1000 ) : ""//
//            description: Math.round(ListItemData.length/1024)+ " KB" 
            status: ListItemData.dir==2 ? Math.round(100 * ListItemData.lastPosition / ListItemData.length) + "%"  : ""
        }
    }
//    Container {
//        layoutProperties: StackLayoutProperties {
//            spaceQuota: -1.0
//        }
//        layout: DockLayout {
//
//        }
//
//        verticalAlignment: VerticalAlignment.Fill
//        horizontalAlignment: HorizontalAlignment.Right
//
//        topPadding: 15.0
//        bottomPadding: 15.0
//        rightPadding: 15.0
//        
//        Label {
//            text: CommonJs.formatSize(Qt._db.getCategorySubitemSize(ListItemData.id))
//            verticalAlignment: VerticalAlignment.Top
//            horizontalAlignment: HorizontalAlignment.Right
//            textStyle.color: Color.DarkGray
//            textStyle.fontWeight: FontWeight.W400
//            textStyle.fontSize: FontSize.Small
//
//        }
//
//        ImageView {
//            id: idFlag
//            imageSource: (ListItemData.flag) ?  "asset:///img/ic_flag.png" : ""
//            verticalAlignment: VerticalAlignment.Bottom
//            horizontalAlignment: HorizontalAlignment.Right
//        }
////        Label {
////            text: "id: " +ListItemData.id
////            horizontalAlignment: HorizontalAlignment.Right
////            textStyle.color: Color.DarkGray
////
////        }
//
//        
//
//    }

}

