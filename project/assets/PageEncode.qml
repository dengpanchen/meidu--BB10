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
    id: idPageEncode

    property variant pgBook: null

    titleBar: TitleBar {
        title: Qt.en?"Encoding":"修复乱码"
    }

    function doSelect(encode) {
        if (pgBook != null) {
            pgBook.encode = encode;
            
           _feeder.setEncode(pgBook.encode);
           _feeder.clear();
           _feeder.jumpTo(pgBook.lastPosition);
           _feeder.loadNext();

            // 不在此保存数据库，直接关闭窗口
            Qt.navigationPane_1.pop(idPageEncode);
        }
    }

    Container {
        topPadding: 20.0
        leftPadding: 50.0
        bottomPadding: 50.0
        rightPadding: 50.0

        Label {
            text: Qt.en?"Click text which looks normal":"点击看上去没有乱码的一段文本"

        }
        
        Container {
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1.0
            
            }

            background: Color.create("#92CDDC")
            topPadding: 20.0
            bottomPadding: 20.0
            topMargin: 10.0
            bottomMargin: 10.0
            leftPadding: 20.0
            leftMargin: 10.0
            rightPadding: 20.0
            rightMargin: 10.0
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                id: idGBK
                text: "GBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBKGBK"
                multiline: true
                verticalAlignment: VerticalAlignment.Fill
                
                
                gestureHandlers: TapHandler {
                    onTapped: {
                        doSelect("GBK");
                    }
                }
                textStyle.fontSize: FontSize.XSmall
                //                textStyle.color: Color.Red
            
            }
        }

        Container {
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1.0
            
            }

            background: Color.create("#FBD5B5")
            topPadding: 20.0
            bottomPadding: 20.0
            topMargin: 10.0
            bottomMargin: 10.0
            leftPadding: 20.0
            leftMargin: 10.0
            rightPadding: 20.0
            rightMargin: 10.0
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                id: idUtf8
                text: "utfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutfutf"
                multiline: true
                verticalAlignment: VerticalAlignment.Fill

                
                gestureHandlers: TapHandler {
                    onTapped: {
                        doSelect("UTF-8");
                    }
                }
                textStyle.fontSize: FontSize.XSmall
                //                textStyle.color: Color.DarkGreen
            }

        }


        Container {
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1.0
            
            }
            background: Color.create("#B2A2C7")
            topPadding: 20.0
            bottomPadding: 20.0
            topMargin: 10.0
            bottomMargin: 10.0
            leftPadding: 20.0
            leftMargin: 10.0
            rightPadding: 20.0
            rightMargin: 10.0
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                id: idIso8859
                text: "StackLayoutPropertiesStackLayoutPropertiesStackLayoutPropertiesStackLayoutPropertiesStackLayoutPropertiesStackLayoutPropertiesStackLayoutPropertiesStackLayoutPropertiesStackLayoutProperties"
                multiline: true
                verticalAlignment: VerticalAlignment.Fill

                
                gestureHandlers: TapHandler {
                    onTapped: {
                        doSelect("UTF-16");
                    }
                }
                textStyle.fontSize: FontSize.XSmall
                //                textStyle.color: Color.Blue
            }
        }

    }

    function loadSampleText(encode) {
//        var dataModel = Qt.idLst.dataModel;
//        var n = dataModel.size();
//
//        var text = ""
//        if (n > 0) {
//            var len = 0;
//            var i;
//
//            for (i = 0; i < n && text.length < 512; i ++) {
//                text += dataModel.data([ i ]).name;
//            }
//
//            // encode
//            text = _feeder.getSampleText(encode);
//        }
//
//        return text;

        return _feeder.getSampleText(encode);
    }
    onCreationCompleted: {

        // 加载部分文本
        idGBK.text = loadSampleText("GBK");
        idUtf8.text = loadSampleText("UTF-8");
        idIso8859.text = loadSampleText("UTF-16");
    }
}
