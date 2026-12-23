#ifndef EPUB_CORE_TYPES_H
#define EPUB_CORE_TYPES_H

#include <cstdint>
#include <string>
#include <vector>

namespace epubcore {

typedef std::u16string U16String;

struct Paragraph {
    int64_t offset;       // UTF-16 code-unit offset in flattened document text
    U16String plain;      // plain text (for search / offset accounting)
    U16String html;       // sanitized HTML fragment for bb::cascades Label
    int chapterIndex;     // spine/TOC chapter index
    Paragraph() : offset(0), chapterIndex(0) {}
};

struct TocEntry {
    U16String title;
    int64_t offset;
    int spineIndex;
    TocEntry() : offset(0), spineIndex(-1) {}
};

struct SearchHit {
    U16String snippet;
    int64_t offset;
    SearchHit() : offset(0) {}
};

class DocumentModel {
public:
    virtual ~DocumentModel() {}
    virtual const std::vector<Paragraph>& paragraphs() const = 0;
    virtual int64_t totalLength() const = 0;
    virtual const std::vector<TocEntry>& toc() const = 0;
    virtual std::vector<SearchHit> search(const U16String& word) const = 0;
};

// Encoding helpers
U16String utf8ToU16(const std::string& s);
std::string u16ToUtf8(const U16String& s);
U16String latin1ToU16(const std::string& s);
U16String utf16leToU16(const std::string& s);
U16String utf16beToU16(const std::string& s);
U16String asciiToU16(const char* s);

// ASCII-only case folding (CJK unaffected)
U16String foldAscii(const U16String& s);
bool containsFolded(const U16String& haystack, const U16String& needle);

// Generic search over a DocumentModel's flattened paragraphs
std::vector<SearchHit> searchDocument(const DocumentModel& doc, const U16String& word,
                                      int maxHits = 2000, int snippetRadius = 28);

} // namespace epubcore

#endif
