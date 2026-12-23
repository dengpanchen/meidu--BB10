function formatSeconds(value) {
        var varTmp = parseInt(value)%3600;
        
        var varH = parseInt(value)/3600;
        var varS = parseInt(varTmp) % 60;
        var varM = parseInt(varTmp)/60;
        
        var varresult = "";
        if(parseInt(varH) == 0)
        	varresult = ""; // 小时如果为空，不显示
        else if(varH < 10)
            varresult += "0" + parseInt(varH);
        else 
            varresult += "" + parseInt(varH);
           
        if(varresult != "")
        	varresult += ":";
        
        
        if(varM < 10)
            varresult += "0" + parseInt(varM);
        else 
            varresult += "" + parseInt(varM);
          
            
        varresult += ":";
        
        
        if(varS < 10)
            varresult += "0" + parseInt(varS);
        else 
            varresult += "" + parseInt(varS);
             

        return varresult;
    }


function formatSeconds2(value) {
    var varTmp = parseInt(value)%3600;
    
    var varH = parseInt(value)/3600;
    var varS = parseInt(varTmp) % 60;
    var varM = parseInt(varTmp)/60;
    
    var varresult = "";
    if(parseInt(varH) == 0)
    	varresult = ""; // 小时如果为空，不显示
    else if(varH < 10)
        varresult += "0" + parseInt(varH);
    else 
        varresult += "" + parseInt(varH);
       
    if(varresult != "")
    	varresult += ":";
    
    
    if(varM < 10)
        varresult += "0" + parseInt(varM);
    else 
        varresult += "" + parseInt(varM);
      
        
    varresult += "'";
    
    
    if(varS < 10)
        varresult += "0" + parseInt(varS);
    else 
        varresult += "" + parseInt(varS);
         
    varresult += "\"";
    
    return varresult;
}


function estimateFileSize(secPassed) {
    var k; // xxxKB per second
    if ("Stereo" == glbArrRecFormat[_setting.recFormatIndex])
        k = 22.17;
    else if ("Mono" == glbArrRecFormat[_setting.recFormatIndex])
        k = 11.08;
    else
        k = 0.0;

    var totalSize = parseInt(secPassed) * parseInt(k);

    if (totalSize > 1024)
        return Math.round(totalSize * 10 / 1024) / 10 + "MB"; // 9.6MB
    else
        return Math.round(totalSize) + "KB"; // 962KB

}

function formatAppendixCounter(count){
	if (count < 10)
		return "00" + count;
	else if (count < 100)
		return "0" + count;
	else
		return "" + count;
	
}

function  trim(str){
    return str.replace(/^\s\s*/, '').replace(/\s\s*$/, '');
}


// 根据扩展名返回书籍编码格式标记（EPUB 走原生 EPUB 解析器）
function bookEncode(path){
    return /\.epub$/i.test(path) ? "EPUB" : "GBK";
}

// 文件/文件夹的大小
function formatSize(bytes){
    if(bytes > 1024*1024)
        return Math.round(bytes*10/1024/1024) / 10 + " MB"; // 9.6MB
    else if(bytes > 1024)
        return Math.round(bytes/1024) + " KB"; // 962KB
    else 
        return "0 KB";
}

function formatCategoryCount(count){
	if (count == 0)
		return "(empty)"
	else if (count == 1)
		return count + " Folder";
	else
		return count + " Folders";
}

// 录音数目
function formatVoiceCount(count){
//	if (count == 0)
//		return "No voice record"
//	else if (count == 1)
//		return count + " Voice Record";
//	else
//		return count + " Voice Records";
	
	if (count == 0)
		return "(empty folder)"
	else if (count == 1)
		return count + " Voice";
	else
		return count + " Voices";
}

// 录音含有的note数目
function formatVoiceSubNoteCount(count) {
	if (count == 0)
		return "Click button to add note when playing";
	else if (count == 1)
		return size + " Item";
	else
		return size + " Items";

}


function formatNoteAndTagOfVoiceCount(noteCount, tagCount){
    var strNote = "";
    var strTag = "";
    var ret = "";
    
    if(noteCount == 0)
        strNote = "";
    else if (noteCount == 1)
        strNote = noteCount + " note" 
    else if (noteCount > 1)
        strNote = noteCount + " notes" 
              
    if(tagCount == 0)
        strTag = "";
    else if (tagCount == 1)
        strTag = tagCount + " tag" 
    else if (tagCount > 1)
        strTag = tagCount + " tags" 
                 
    if(strNote == "" && strTag == "")
        return "(no note)";
    else if(strNote == "")
        return strTag;
    else if(strTag == "")
        return strNote;
    else 
        return strNote + ", " + strTag;
}


function getCategoryById(dataModel, categoryId) {
	// console.log("getIndexPath : " + categoryId);

	var count = dataModel.childCount([]); // for root
	// console.log("dataModel count: " + count);

	var data;
	for (var i = 0; i < count; i++) {
		data = dataModel.data([ i ]);
		// console.log("data: " + data);

		if (data.id == categoryId) {
//			console.log("[i]: " + [ i ]);
			return data;
		}
	}

	return null;

}


function getRecentCount(index){
	if(index == 0)
		return 3;
	else if(index ==1)
		return 5;
	else
		return 10;
}




// Converts the VisualStyle value to a string and returns the string 
function themeStyleToString() {
	var theme = Application.themeSupport.theme.colorTheme.style;
	
    switch (theme) {
        case VisualStyle.Bright:
            return "Theme:Bright"
        case VisualStyle.Dark:
            return "Theme:Dark"
    }
    return "Theme: Unknown"
}

function timeSince(sec) {
	if(sec <= 0){
		return "未读"
	}
	
    var seconds = Math.floor(((new Date().getTime() / 1000) - sec)), interval = Math.floor(seconds / 31536000);
    if (interval > 1) return (Qt.en?"%L1 year ago":"%L1年前（汗）").arg(interval);
    interval = Math.floor(seconds / 2592000);
    if (interval > 1) return (Qt.en?"%L1 months ago":"%L1月前").arg(interval)
    interval = Math.floor(seconds / 86400);
    if (interval >= 1) return (Qt.en?"%L1 days ago":"%L1天前").arg(interval)
    interval = Math.floor(seconds / 3600);
    if (interval >= 1) return (Qt.en?"%L1 hours ago":"%L1小时前").arg(interval)
    interval = Math.floor(seconds / 60);
    if (interval > 1) return (Qt.en?"%L1 minutes ago":"%L1分钟前").arg(interval)
    return (Qt.en?"just now":"刚刚");
}


function getBookByPath(dataModel, path) {
	// console.log("getIndexPath : " + categoryId);

	var count = dataModel.childCount([]); // for root
	// console.log("dataModel count: " + count);

	var data;
	for (var i = 0; i < count; i++) {
		data = dataModel.data([ i ]);
		// console.log("data: " + data);

		if (data.path == path) {
//			console.log("[i]: " + [ i ]);
			return data;
		}
	}

	return null;

}