#ifndef EPUB_CORE_XHTML_TO_HTML_H
#define EPUB_CORE_XHTML_TO_HTML_H

#include "types.h"
#include "xml_util.h"

namespace epubcore {

// Converts an XHTML <body> node into safe HTML paragraph fragments.
// Offsets are assigned so that offset[i+1] = offset[i] + plain[i].size() + 1.
void xhtmlBodyToParagraphs(const XmlNode& body, std::vector<Paragraph>& out,
                           int chapterIndex, int64_t* cursor);

} // namespace epubcore

#endif
