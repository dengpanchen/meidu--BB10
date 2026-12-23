#include "types.h"

#include <algorithm>
#include <cstddef>

namespace epubcore {

U16String utf8ToU16(const std::string& s) {
    U16String out;
    out.reserve(s.size());
    size_t i = 0, n = s.size();
    while (i < n) {
        unsigned char c = static_cast<unsigned char>(s[i]);
        if (c < 0x80) {
            out.push_back(static_cast<char16_t>(c));
            ++i;
        } else if ((c & 0xE0) == 0xC0 && i + 1 < n) {
            unsigned char c1 = static_cast<unsigned char>(s[i + 1]);
            if ((c1 & 0xC0) != 0x80) { out.push_back(0xFFFD); ++i; continue; }
            uint32_t cp = ((uint32_t)(c & 0x1F) << 6) | (c1 & 0x3F);
            out.push_back(static_cast<char16_t>(cp));
            i += 2;
        } else if ((c & 0xF0) == 0xE0 && i + 2 < n) {
            unsigned char c1 = static_cast<unsigned char>(s[i + 1]);
            unsigned char c2 = static_cast<unsigned char>(s[i + 2]);
            if ((c1 & 0xC0) != 0x80 || (c2 & 0xC0) != 0x80) { out.push_back(0xFFFD); ++i; continue; }
            uint32_t cp = ((uint32_t)(c & 0x0F) << 12) | ((uint32_t)(c1 & 0x3F) << 6) | (c2 & 0x3F);
            out.push_back(static_cast<char16_t>(cp));
            i += 3;
        } else if ((c & 0xF8) == 0xF0 && i + 3 < n) {
            unsigned char c1 = static_cast<unsigned char>(s[i + 1]);
            unsigned char c2 = static_cast<unsigned char>(s[i + 2]);
            unsigned char c3 = static_cast<unsigned char>(s[i + 3]);
            if ((c1 & 0xC0) != 0x80 || (c2 & 0xC0) != 0x80 || (c3 & 0xC0) != 0x80) {
                out.push_back(0xFFFD); ++i; continue;
            }
            uint32_t cp = ((uint32_t)(c & 0x07) << 18) | ((uint32_t)(c1 & 0x3F) << 12) |
                          ((uint32_t)(c2 & 0x3F) << 6) | (c3 & 0x3F);
            cp -= 0x10000;
            out.push_back(static_cast<char16_t>(0xD800 + (cp >> 10)));
            out.push_back(static_cast<char16_t>(0xDC00 + (cp & 0x3FF)));
            i += 4;
        } else {
            out.push_back(0xFFFD);
            ++i;
        }
    }
    return out;
}

std::string u16ToUtf8(const U16String& s) {
    std::string out;
    out.reserve(s.size());
    for (size_t i = 0; i < s.size(); ++i) {
        uint32_t cp = static_cast<uint16_t>(s[i]);
        if (cp >= 0xD800 && cp <= 0xDBFF && i + 1 < s.size()) {
            uint32_t lo = static_cast<uint16_t>(s[i + 1]);
            if (lo >= 0xDC00 && lo <= 0xDFFF) {
                cp = 0x10000 + ((cp - 0xD800) << 10) + (lo - 0xDC00);
                ++i;
            }
        }
        if (cp < 0x80) {
            out.push_back(static_cast<char>(cp));
        } else if (cp < 0x800) {
            out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else if (cp < 0x10000) {
            out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        } else {
            out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
    }
    return out;
}

U16String latin1ToU16(const std::string& s) {
    U16String out;
    out.reserve(s.size());
    for (size_t i = 0; i < s.size(); ++i)
        out.push_back(static_cast<char16_t>(static_cast<unsigned char>(s[i])));
    return out;
}

U16String utf16leToU16(const std::string& s) {
    U16String out;
    size_t n = s.size() / 2;
    out.reserve(n);
    for (size_t i = 0; i < n; ++i) {
        unsigned char a = static_cast<unsigned char>(s[2 * i]);
        unsigned char b = static_cast<unsigned char>(s[2 * i + 1]);
        out.push_back(static_cast<char16_t>(a | (b << 8)));
    }
    return out;
}

U16String utf16beToU16(const std::string& s) {
    U16String out;
    size_t n = s.size() / 2;
    out.reserve(n);
    for (size_t i = 0; i < n; ++i) {
        unsigned char a = static_cast<unsigned char>(s[2 * i]);
        unsigned char b = static_cast<unsigned char>(s[2 * i + 1]);
        out.push_back(static_cast<char16_t>((a << 8) | b));
    }
    return out;
}

U16String asciiToU16(const char* s) {
    U16String out;
    if (!s) return out;
    while (*s) out.push_back(static_cast<char16_t>(static_cast<unsigned char>(*s++)));
    return out;
}

U16String foldAscii(const U16String& s) {
    U16String out(s);
    for (size_t i = 0; i < out.size(); ++i) {
        char16_t c = out[i];
        if (c >= u'A' && c <= u'Z') out[i] = static_cast<char16_t>(c - u'A' + u'a');
    }
    return out;
}

bool containsFolded(const U16String& haystack, const U16String& needle) {
    if (needle.empty()) return false;
    return haystack.find(needle) != U16String::npos;
}

std::vector<SearchHit> searchDocument(const DocumentModel& doc, const U16String& word,
                                      int maxHits, int snippetRadius) {
    std::vector<SearchHit> hits;
    U16String needle = foldAscii(word);
    if (needle.empty()) return hits;
    const std::vector<Paragraph>& ps = doc.paragraphs();
    for (size_t i = 0; i < ps.size() && (int)hits.size() < maxHits; ++i) {
        U16String folded = foldAscii(ps[i].plain);
        size_t pos = 0;
        while ((int)hits.size() < maxHits) {
            size_t found = folded.find(needle, pos);
            if (found == U16String::npos) break;
            size_t begin = found > (size_t)snippetRadius ? found - snippetRadius : 0;
            size_t end = found + needle.size() + snippetRadius;
            if (end > ps[i].plain.size()) end = ps[i].plain.size();
            SearchHit hit;
            hit.offset = ps[i].offset + (int64_t)found;
            hit.snippet = ps[i].plain.substr(begin, end - begin);
            hits.push_back(hit);
            pos = found + needle.size();
        }
    }
    return hits;
}

} // namespace epubcore
