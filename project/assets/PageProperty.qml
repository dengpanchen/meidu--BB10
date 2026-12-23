/* Copyright (c) 2012 Research In Motion Limited.
 * 
 */

import bb.cascades 1.2
import bb.system 1.2

import qapps.library 1.0
import "Common.js" as CommonJs

Page {
    id: idPageProperty
    property variant pgBook: null

    
    
    
    
    titleBar: TitleBar {
        title: Qt.en?"Detail of Book":"书籍详情"
    }

    Container {
        
        Container {
            leftPadding: 20.0
            topPadding: 20.0
            rightPadding: 20.0
            bottomPadding: 20.0
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                text: Qt.en?"Name":"文件名："
            }
            
            Label {
                text: pgBook == null ? Qt.en?"Unknown error":"未知错误" : pgBook.name
                horizontalAlignment: HorizontalAlignment.Fill
                textStyle.fontSize: FontSize.Small
                textStyle.textAlign: TextAlign.Left
                textStyle.color: Color.DarkGray
            }

        }
        
        Divider {
            
        }
        
        Container {
            leftPadding: 20.0
            topPadding: 20.0
            rightPadding: 20.0
            bottomPadding: 20.0
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                text: Qt.en?"Size":"大小："
            }
            
            Label {
                text: pgBook == null ? Qt.en?"":"未知错误" : Qt.en?"":"约" + CommonJs.formatSize(
                    pgBook.encode == "EPUB" ? Qt._app.getFileSize(pgBook.path) : pgBook.length *2)
                horizontalAlignment: HorizontalAlignment.Fill
                textStyle.fontSize: FontSize.Small
                textStyle.textAlign: TextAlign.Left
                textStyle.color: Color.DarkGray
            }
        
        }
        
        Divider {
            
        }
        
        
        Container {
            leftPadding: 20.0
            topPadding: 20.0
            rightPadding: 20.0
            bottomPadding: 20.0
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                text: Qt.en?"File path":"路径："
            }
            
            Label {
                text: pgBook == null ? Qt.en?"Unknown error":"未知错误" : pgBook.path
                horizontalAlignment: HorizontalAlignment.Fill
                textStyle.fontSize: FontSize.Small
                textStyle.textAlign: TextAlign.Left
                multiline: true
                textStyle.color: Color.DarkGray
            }
        
        }
        Divider {
        
        }
        
        
        Container {
            leftPadding: 20.0
            topPadding: 20.0
            rightPadding: 20.0
            bottomPadding: 20.0
            horizontalAlignment: HorizontalAlignment.Fill
            Label {
                text: Qt.en?"Progress":"阅读进度："
            }
            
            Label {
                text: Math.round(1000 * pgBook.lastPosition / pgBook.length) / 10 + "%"
                horizontalAlignment: HorizontalAlignment.Fill
                textStyle.fontSize: FontSize.Small
                textStyle.textAlign: TextAlign.Left
                multiline: true
                textStyle.color: Color.DarkGray
            }
        
        }
    }
    


    onCreationCompleted: {
        
    }



    actions: [
        
        ActionItem {
            enabled: (pgBook != null)
            title:Qt.en?"Delete Book":"物理删除"
            ActionBar.placement: ActionBarPlacement.Signature
            imageSource: "asset:///img/ic_delete.png"
       
       
            onTriggered: {
                var selectedItem = pgBook;
                
                if(selectedItem != null){
                    idDlgDelConfirm.selectedItem = selectedItem;
                    idDlgDelConfirm.show();
                }
            
            }
            
            attachedObjects: [
//                SystemDialog {
//                    id: idToastDel
//                    property variant selectedItem : null
//                    
//                    title: qsTr("成功删除")
//                    body: qsTr("成功删除电子书,再也找不回来啦.\n本窗口将自动关闭")
//                    confirmButton.label: qsTr("知道了")
//                    confirmButton.enabled: true
//                    onFinished: {
//                    }
//                    cancelButton.enabled: false
//                },
                SystemDialog {
                    id: idDlgDelConfirm
                    property variant selectedItem : null
                    
                    title: Qt.en?"Delete Book":qsTr("删除电子书")
                    body: Qt.en?"Will delte book, continue?":qsTr("将会从手机中删除电子书文件，确定?")
                    confirmButton.label: qsTr("删除")
                    confirmButton.enabled: true
                    cancelButton.label: qsTr("取消")
                    onFinished: {
                        var x = result;
                        if (x == SystemUiResult.ConfirmButtonSelection) {
                            if (Qt._app.deleteFile(selectedItem.path)) {
                                // 删除数据库
                                var book = Qt._db.readBookRecord(selectedItem.path);
                                if (book.id != -1) {
                                    Qt._db.deleteBookRecord(book.id);
                                }
                                // 刷新
                                Qt.idPageLibrary.refreshAll();
//                                // 提示
//                                idToastDel.show();

                                
                                // 关闭窗口
                                Qt.navigationPane_1.pop(idPageProperty);
                                
                                if(Qt.idPageRecord != null){
                                    Qt.navigationPane_1.pop(Qt.idPageRecord);
                                }
                            }
                        }
                    }
                }
            ]
            
        }
    ]
}
