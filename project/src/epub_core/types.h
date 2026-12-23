#ifndef EPUB_CORE_TYPES_H
#define EPUB_CORE_TYPES_H

#include <stdint.h>
#include <cwchar>
#include <iosfwd>
#include <string>
#include <vector>

namespace epubcore {

// Portable char16_t traits (QNX Dinkumware libcpp has no std::u16string).
struct U16Traits {
    typedef char16_t char_type;
    typedef int int_type;
    typedef std::streamoff off_type;
    typedef std::mbstate_t state_type;
    typedef std::fpos<state_type> pos_type;
    static void assign(char_type& a, const char_type& b) { a = b; }
    static bool eq(char_type a, char_type b) { return a == b; }
    static bool lt(char_type a, char_type b) { return a < b; }
    static int compare(const char_type* a, const char_type* b, size_t n) {
        for (size_t i = 0; i < n; ++i) {
            if (a[i] < b[i]) return -1;
            if (a[i] > b[i]) return 1;
        }
        return 0;
    }
    static size_t length(const char_type* s) { size_t n = 0; while (s[n]) ++n; return n; }
    static const char_type* find(const char_type* s, size_t n, const char_type& c) {
        for (size_t i = 0; i < n; ++i) if (s[i] == c) return s + i;
        return 0;
    }
    static char_type* move(char_type* d, const char_type* s, size_t n) {
        if (d < s) for (size_t i = 0; i < n; ++i) d[i] = s[i];
        else for (size_t i = n; i > 0; --i) d[i - 1] = s[i - 1];
        return d;
    }
    static char_type* copy(char_type* d, const char_type* s, size_t n) {
        for (size_t i = 0; i < n; ++i) d[i] = s[i];
        return d;
    }
    static char_type* assign(char_type* d, size_t n, char_type c) {
        for (size_t i = 0; i < n; ++i) d[i] = c;
        return d;
    }
    static char_type to_char_type(int_type c) { return (char_type)c; }
    static int_type to_int_type(char_type c) { return (int_type)c; }
    static bool eq_int_type(int_type a, int_type b) { return a == b; }
    static int_type eof() { return (int_type)-1; }
    static int_type not_eof(int_type c) { return c == eof() ? 0 : c; }
};

typedef std::basic_string<char16_t, U16Traits> U16String;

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
