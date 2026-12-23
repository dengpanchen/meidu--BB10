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

import bb.cascades 1.2

Container {
    background: /*ListItem.selected || ListItem.active  ? Color.create("#5500A8DF") : */ Color.Transparent
    topPadding: 15 // 段间距。屏幕顶部距离不再这里设置
    bottomPadding:15
    
    horizontalAlignment: HorizontalAlignment.Fill

    layoutProperties: StackLayoutProperties {
        spaceQuota: 1.0

    }
    layout: StackLayout {
        orientation: LayoutOrientation.LeftToRight

    }

    Label {
//        text: "<span style='text-decoration:underline'>" + ListItemData.name + "</span>"
        text: "<span style='letter-spacing: 0%' >" + ListItemData.name + "</span>"
//        text: "<html><head><style>
//        p {font-style:italic;font-weight:bold;color:red}
//        </style></head>
//        <p>字呢汉字呢汉字呢汉字呢汉字呢汉字呢汉字呢汉字呢汉字</p>
//        </html>"

//        text: "<html><head><style>
//        p{ text-decoration:none;  border-bottom:1px solid #00ff00; display: inline-block;  padding-bottom:1px;  color:red}
//        </style></head>
//        <p>字呢汉字呢汉字呢汉字呢汉字呢汉字呢汉字呢汉字呢汉字</p>
//        </html>"
        
        
        multiline: true

        textStyle.color: (Qt._setting.recGainIndex == 0) ? Color.create("#0") :  (Qt._setting.recGainIndex == 1) ? Color.create("#777777") :   Color.create(Qt._setting.cmPwd) 
        
        textStyle.fontSize: (Qt._setting.recPostIndex == 0) ? FontSize.XXLarge : (Qt._setting.recPostIndex == 1) ? FontSize.XLarge : (Qt._setting.recPostIndex == 2) ? FontSize.Large :  (Qt._setting.recPostIndex == 3) ? FontSize.Medium : (Qt._setting.recPostIndex == 4) ? FontSize.Small :  (Qt._setting.recPostIndex == 5) ? FontSize.XSmall : FontSize.Medium

        textStyle.base: Qt.idTextStyleDefinition.style
        textStyle.fontFamily: "stxihei"
        
        textStyle.textAlign: TextAlign.Justify
        textFormat: TextFormat.Html
        textStyle.lineHeight: Qt._setting.recDefaultFolderId == 0 ? 1.5 : Qt._setting.recDefaultFolderId == 1 ? 1.2 : Qt._setting.recDefaultFolderId == 2 ? 1.0 : Qt._setting.recDefaultFolderId == 3 ? 0.8 : 1.0
        textStyle.fontWeight: FontWeight.Normal

//        textStyle.lineHeight:1.0
//        textStyle.fontSize: FontSize.PointValue
//        textStyle.fontSizeValue: 8
    }
    
    Container {
        layoutProperties: StackLayoutProperties {
            spaceQuota: 1.0

        }
        verticalAlignment: VerticalAlignment.Fill

    }
    
}

