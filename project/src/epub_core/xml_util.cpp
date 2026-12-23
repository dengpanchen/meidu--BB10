#include "xml_util.h"

#include <algorithm>
#include <cctype>
#include <cstring>

namespace epubcore {

namespace {

struct NamedEntity { const char* name; char16_t value; };
const NamedEntity ENTITIES[] = {
    {"amp", u'&'}, {"lt", u'<'}, {"gt", u'>'}, {"quot", u'"'}, {"apos", u'\''},
    {"nbsp", 0x00A0}, {"iexcl", 0x00A1}, {"cent", 0x00A2}, {"pound", 0x00A3},
    {"yen", 0x00A5}, {"brvbar", 0x00A6}, {"sect", 0x00A7}, {"uml", 0x00A8},
    {"copy", 0x00A9}, {"ordf", 0x00AA}, {"laquo", 0x00AB}, {"not", 0x00AC},
    {"reg", 0x00AE}, {"macr", 0x00AF}, {"deg", 0x00B0}, {"plusmn", 0x00B1},
    {"sup2", 0x00B2}, {"sup3", 0x00B3}, {"acute", 0x00B4}, {"micro", 0x00B5},
    {"para", 0x00B6}, {"middot", 0x00B7}, {"cedil", 0x00B8}, {"sup1", 0x00B9},
    {"ordm", 0x00BA}, {"raquo", 0x00BB}, {"frac14", 0x00BC}, {"frac12", 0x00BD},
    {"frac34", 0x00BE}, {"iquest", 0x00BF}, {"times", 0x00D7}, {"divide", 0x00F7},
    {"ndash", 0x2013}, {"mdash", 0x2014}, {"lsquo", 0x2018}, {"rsquo", 0x2019},
    {"sbquo", 0x201A}, {"ldquo", 0x201C}, {"rdquo", 0x201D}, {"bdquo", 0x201E},
    {"dagger", 0x2020}, {"Dagger", 0x2021}, {"bull", 0x2022}, {"hellip", 0x2026},
    {"permil", 0x2030}, {"lsaquo", 0x2039}, {"rsaquo", 0x203A}, {"euro", 0x20AC},
    {"trade", 0x2122}, {"larr", 0x2190}, {"uarr", 0x2191}, {"rarr", 0x2192},
    {"darr", 0x2193}, {"alpha", 0x03B1}, {"beta", 0x03B2}, {"gamma", 0x03B3},
    {"eacute", 0x00E9}, {"egrave", 0x00E8}, {"agrave", 0x00E0}, {"aacute", 0x00E1},
    {"uuml", 0x00FC}, {"ouml", 0x00F6}, {"auml", 0x00E4}, {"szlig", 0x00DF},
    {"Eacute", 0x00C9}, {"Ouml", 0x00D6}, {"Auml", 0x00C4}, {"Uuml", 0x00DC}
};

std::string localName(const std::string& s) {
    size_t colon = s.rfind(':');
    return colon == std::string::npos ? s : s.substr(colon + 1);
}

bool isWs(char16_t c) {
    return c == u' ' || c == u'\t' || c == u'\r' || c == u'\n';
}

std::string u16ToLowerAscii(const U16String& s) {
    std::string r;
    for (size_t i = 0; i < s.size(); ++i) {
        char16_t c = s[i];
        if (c < 128) r.push_back((char)(c >= u'A' && c <= u'Z' ? c - u'A' + u'a' : c));
    }
    return r;
}

} // namespace

U16String decodeXmlEntities(const U16String& s) {
    U16String out;
    out.reserve(s.size());
    size_t i = 0, n = s.size();
    while (i < n) {
        if (s[i] != u'&') { out.push_back(s[i++]); continue; }
        size_t semi = s.find(u';', i + 1);
        if (semi == std::string::npos || semi - i > 16) { out.push_back(s[i++]); continue; }
        U16String body = s.substr(i + 1, semi - i - 1);
        if (body.empty()) { out.push_back(s[i++]); continue; }
        if (body[0] == u'#') {
            unsigned long cp = 0;
            bool hex = body.size() > 1 && (body[1] == u'x' || body[1] == u'X');
            size_t start = hex ? 2 : 1;
            bool ok = body.size() > start;
            for (size_t k = start; k < body.size(); ++k) {
                char16_t c = body[k];
                int digit = -1;
                if (c >= u'0' && c <= u'9') digit = c - u'0';
                else if (hex && c >= u'a' && c <= u'f') digit = c - u'a' + 10;
                else if (hex && c >= u'A' && c <= u'F') digit = c - u'A' + 10;
                else { ok = false; break; }
                cp = cp * (hex ? 16ul : 10ul) + (unsigned long)digit;
                if (cp > 0x10FFFFul) { ok = false; break; }
            }
            if (!ok) { out.push_back(s[i++]); continue; }
            if (cp < 0x10000) {
                out.push_back((char16_t)cp);
            } else {
                cp -= 0x10000;
                out.push_back((char16_t)(0xD800 + (cp >> 10)));
                out.push_back((char16_t)(0xDC00 + (cp & 0x3FF)));
            }
            i = semi + 1;
            continue;
        }
        std::string name = u16ToLowerAscii(body);
        bool found = false;
        for (size_t k = 0; k < sizeof(ENTITIES) / sizeof(ENTITIES[0]); ++k) {
            if (name == ENTITIES[k].name) {
                out.push_back(ENTITIES[k].value);
                found = true;
                break;
            }
        }
        if (found) { i = semi + 1; continue; }
        out.push_back(s[i++]);
    }
    return out;
}

U16String detectAndDecode(const std::string& bytes) {
    size_t n = bytes.size();
    const unsigned char* d = reinterpret_cast<const unsigned char*>(bytes.data());
    if (n >= 3 && d[0] == 0xEF && d[1] == 0xBB && d[2] == 0xBF)
        return utf8ToU16(bytes.substr(3));
    if (n >= 2 && d[0] == 0xFF && d[1] == 0xFE)
        return utf16leToU16(bytes.substr(2));
    if (n >= 2 && d[0] == 0xFE && d[1] == 0xFF)
        return utf16beToU16(bytes.substr(2));

    // Inspect XML declaration for encoding
    size_t head = n < 512 ? n : 512;
    std::string ascii;
    for (size_t i = 0; i < head; ++i) {
        unsigned char c = d[i];
        if (c == 0 && i % 2 == 1) continue; // UTF-16 ASCII-ish
        ascii.push_back((char)(c & 0x7F));
    }
    std::string lower = ascii;
    for (size_t i = 0; i < lower.size(); ++i)
        if (lower[i] >= 'A' && lower[i] <= 'Z') lower[i] = (char)(lower[i] - 'A' + 'a');
    size_t encPos = lower.find("encoding");
    if (encPos != std::string::npos && encPos < 200) {
        size_t q1 = ascii.find('"', encPos);
        size_t q2 = q1 == std::string::npos ? std::string::npos : ascii.find('"', q1 + 1);
        if (q1 != std::string::npos && q2 != std::string::npos) {
            std::string enc = lower.substr(q1 + 1, q2 - q1 - 1);
            if (enc.find("utf-16le") != std::string::npos) return utf16leToU16(bytes);
            if (enc.find("utf-16be") != std::string::npos) return utf16beToU16(bytes);
            if (enc.find("utf-16") != std::string::npos) {
                size_t zeroes = 0;
                for (size_t i = 0; i < head && i < 64; ++i) if (d[i] == 0) ++zeroes;
                return (zeroes > 0 && d[0] != 0) ? utf16leToU16(bytes) : utf16beToU16(bytes);
            }
            if (enc.find("iso-8859-1") != std::string::npos || enc.find("latin1") != std::string::npos)
                return latin1ToU16(bytes);
        }
    }
    // Heuristic UTF-16 without BOM
    if (n >= 4 && ((d[0] != 0 && d[1] == 0 && d[2] != 0 && d[3] == 0))) return utf16leToU16(bytes);
    if (n >= 4 && ((d[0] == 0 && d[1] != 0 && d[2] == 0 && d[3] != 0))) return utf16beToU16(bytes);
    return utf8ToU16(bytes);
}

class Parser {
public:
    Parser(const U16String& s) : err(0), s(s), i(0), n(s.size()) {}
    std::string* err;

    bool parse(XmlNode& root) {
        root = XmlNode();
        skipProlog();
        while (i < n) {
            if (isWs(s[i])) { ++i; continue; }
            if (s[i] == u'<') {
                if (i + 1 >= n) break;
                if (s[i + 1] == u'?') { skipPI(); continue; }
                if (s[i + 1] == u'!') { skipMarkup(); continue; }
                if (s[i + 1] == u'/') { ++i; skipTo(u'>'); continue; }
                return parseElement(root);
            }
            ++i;
        }
        return !root.tag.empty();
    }

private:
    const U16String& s;
    size_t i;
    size_t n;

    void skipTo(char16_t c) {
        while (i < n && s[i] != c) ++i;
        if (i < n) ++i;
    }
    void skipPI() {
        i += 2;
        while (i + 1 < n && !(s[i] == u'?' && s[i + 1] == u'>')) ++i;
        i = (i + 2 <= n) ? i + 2 : n;
    }
    void skipMarkup(U16String* cdataOut = 0) {
        // handles <!-- -->, <![CDATA[ ]]>, <!DOCTYPE ...>
        if (i + 3 < n && s[i + 1] == u'-' && s[i + 2] == u'-') {
            i += 3;
            while (i + 2 < n && !(s[i] == u'-' && s[i + 1] == u'-' && s[i + 2] == u'>')) ++i;
            i = (i + 3 <= n) ? i + 3 : n;
        } else if (i + 8 < n && s.substr(i, 9) == u"<![CDATA[") {
            i += 9;
            size_t start = i;
            while (i + 2 < n && !(s[i] == u']' && s[i + 1] == u']' && s[i + 2] == u'>')) ++i;
            if (cdataOut) cdataOut->append(s.substr(start, i - start));
            i = (i + 3 <= n) ? i + 3 : n;
        } else {
            ++i;
            int depth = 0;
            while (i < n) {
                if (s[i] == u'[') ++depth;
                else if (s[i] == u']' && depth > 0) --depth;
                else if (s[i] == u'>' && depth == 0) { ++i; break; }
                ++i;
            }
        }
    }
    void skipProlog() {
        while (i < n) {
            if (isWs(s[i])) { ++i; continue; }
            if (s[i] == u'<') {
                if (i + 1 < n && s[i + 1] == u'?') { skipPI(); continue; }
                if (i + 1 < n && s[i + 1] == u'!') { skipMarkup(); continue; }
                break;
            }
            break;
        }
    }
    std::string readName() {
        std::string name;
        while (i < n) {
            char16_t c = s[i];
            if ((c >= u'a' && c <= u'z') || (c >= u'A' && c <= u'Z') ||
                (c >= u'0' && c <= u'9') || c == u'_' || c == u':' || c == u'-' || c == u'.') {
                name.push_back((char)c);
                ++i;
            } else break;
        }
        return name;
    }
    bool parseElement(XmlNode& node) {
        if (i >= n || s[i] != u'<') return false;
        ++i;
        std::string fullTag = readName();
        if (fullTag.empty()) { if (err) *err = "missing tag name"; return false; }
        node = XmlNode();
        node.isText = false;
        node.tag = localName(fullTag);

        while (i < n) {
            while (i < n && isWs(s[i])) ++i;
            if (i >= n) break;
            if (s[i] == u'>') { ++i; break; }
            if (s[i] == u'/') { ++i; if (i < n && s[i] == u'>') ++i; return true; }
            std::string attrFull = readName();
            if (attrFull.empty()) { ++i; continue; }
            while (i < n && isWs(s[i])) ++i;
            if (i >= n || s[i] != u'=') continue;
            ++i;
            while (i < n && isWs(s[i])) ++i;
            if (i >= n || (s[i] != u'"' && s[i] != u'\'')) continue;
            char16_t quote = s[i++];
            size_t start = i;
            while (i < n && s[i] != quote) ++i;
            XmlAttr a;
            a.name = localName(attrFull);
            a.value = decodeXmlEntities(s.substr(start, i - start));
            if (i < n) ++i;
            node.attrs.push_back(a);
        }

        U16String textBuf;
        while (i < n) {
            if (s[i] == u'<') {
                if (i + 1 < n && s[i + 1] == u'/') {
                    if (textBuf.size()) {
                        XmlNode t;
                        t.isText = true;
                        t.text = decodeXmlEntities(textBuf);
                        node.children.push_back(t);
                    }
                    i += 2;
                    std::string closeTag = localName(readName());
                    while (i < n && s[i] != u'>') ++i;
                    if (i < n) ++i;
                    // tolerate mismatched closing tags for malformed real-world XHTML
                    (void)closeTag;
                    return true;
                }
                if (i + 1 < n && s[i + 1] == u'?') { skipPI(); continue; }
                if (i + 1 < n && s[i + 1] == u'!') { skipMarkup(&textBuf); continue; }
                if (textBuf.size()) {
                    XmlNode t;
                    t.isText = true;
                    t.text = decodeXmlEntities(textBuf);
                    node.children.push_back(t);
                    textBuf.clear();
                }
                XmlNode child;
                if (!parseElement(child)) return false;
                node.children.push_back(child);
            } else {
                textBuf.push_back(s[i++]);
            }
        }
        if (textBuf.size()) {
            XmlNode t;
            t.isText = true;
            t.text = decodeXmlEntities(textBuf);
            node.children.push_back(t);
        }
        return true;
    }
};

bool parseXmlBytes(const std::string& bytes, XmlNode& root, std::string* err) {
    U16String text = detectAndDecode(bytes);
    Parser p(text);
    p.err = err;
    return p.parse(root);
}

} // namespace epubcore
