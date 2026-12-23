/* Copyright (c) 2012 Research In Motion Limited.
 * 
 */

import bb.cascades 1.2
import bb.system 1.2

import qapps.library 1.0
import "Common.js" as CommonJs

Page {
    id: idPageChapter
    property variant pgBook: null
    
    
    
    
    titleBar: TitleBar {
        title: (pgBook != null && pgBook.encode == "EPUB") ? "目录" : "提取章节"
    }

    Container {
        
        Header {
            id: idHeader
            title: "点击实现跳转"
            subtitle: ""
        }
        
        
        ListView {
            id: idListView
            dataModel: _feeder.dataModelChapterResult
            
            listItemComponents: [
                ListItemComponent {
                    type: "item"
                    // items
                    StandardListItem {
                        id: idStandardListItem
                        
                        title: ListItemData.name
                        description: "点击跳转"
                        status: Math.round(100 * ListItemData.offset / Qt.idPageChapter.pgBook.length) + "%"
                    }
                }
            ]
            
            onTriggered: {
                var selectedItem = dataModel.data(indexPath);
                
                // 读书窗口（已打开）跳转
                var loadStart;
                if(selectedItem.offset - 20 > 0){
                    loadStart = selectedItem.offset - 20;
                }
                else{
                    loadStart = 0;
                }
                pgBook.lastPosition = loadStart;
                
                // 跳转
                _feeder.clear();
                _feeder.jumpTo(pgBook.lastPosition);
                _feeder.loadNext();
        
                // pop
                Qt.navigationPane_1.pop(idPageChapter);
            }

        }
    }
    


    onCreationCompleted: {
        Qt.idPageChapter = idPageChapter;
        
        var searchWord = "第[\\d一二三四五六七八九十百千零〇]+[章节]+"; //第.*{1-8}[^章]章
        _feeder.searchChapter( searchWord );
        
    }



//    actions: [
//        
//        ActionItem {
//            enabled: (pgBook != null)
//            title:"物理删除"
//            ActionBar.placement: ActionBarPlacement.OnBar
//            
//            onTriggered: {
//                idToastXXX.show();
//            }
//            imageSource: "asset:///img/ic_delete.png"
//       
//       
//            attachedObjects: [
//                SystemToast {
//                    id: idToastXXX
//                    body: qsTr("此功能还未添加哦")
//                    icon: "asset:///img/ic_info.png"
//                }
//            ]
//            
//        }
//    ]
}
