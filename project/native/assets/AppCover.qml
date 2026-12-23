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
import qapps.library 1.0
import bb.system 1.0

import "Common.js" as CommonJs

Container {
    leftPadding: 20
    rightPadding: 20
    topPadding: 20
    bottomPadding: 20

    function update() {
        //        console.log("Qt.idPageRecord: " + Qt.idPageRecord);
        //        console.log("Qt.idPageRecord.pgBook: " + Qt.idPageRecord.pgBook);

        if (Qt.idPageRecord != null) {
            if (Qt.idPageRecord.pgBook != null) {
                idBookName.text = Qt.idPageRecord.pgBook.name;
                idPrg.text = Math.round(1000 * Qt.idPageRecord.pgBook.lastPosition / Qt.idPageRecord.pgBook.length) / 10 + "%";
                
                idImgview.visible = false;
                
                return;
            }
        }

        // if not in reading state
        idBookName.text = Qt.en ? "Happy reading" : "开卷有益";
        idPrg.text = "莓读 " //Application.applicationName;
        idImgview.visible = true;

    }

    Container {
        verticalAlignment: VerticalAlignment.Center
        horizontalAlignment: HorizontalAlignment.Center
        Label {
            id: idBookName
            text: "书名"
            horizontalAlignment: HorizontalAlignment.Center
            textStyle.color: Color.White
            multiline: true
            textStyle.fontSize: FontSize.Medium
        }

        Label {
            id: idPrg
            text: "xx%"
            textStyle.fontSize: FontSize.XXLarge
            horizontalAlignment: HorizontalAlignment.Center
            textStyle.color: Color.White
        }

        ImageView {
            id: idImgview
            imageSource: "asset:///img/icon.png"
            preferredWidth: 96.0
            preferredHeight: 96.0
            horizontalAlignment: HorizontalAlignment.Center
            visible: (Qt.idPageRecord == null || Qt.idPageRecord.pgBook == null)
        }
    }

    onCreationCompleted: {
        update();

        idTimerStatus.start();
    }

        attachedObjects: [
            QTimer {
                id: idTimerStatus
                interval: 5000
                onTimeout: {
                    update();
                }
            }
        ]
    background: Color.Black
    opacity: 0.8
    layout: DockLayout {

    }

}
