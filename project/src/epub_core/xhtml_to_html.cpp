#include "xhtml_to_html.h"

#include <cstring>

namespace epubcore {

namespace {

bool inList(const char* const* list, size_t count, const std::string& tag) {
    for (size_t i = 0; i < count; ++i)
        if (tag == list[i]) return true;
    return false;
}

const char* const SKIP_TAGS[] = {
    "script", "style", "head", "svg", "math", "iframe", "object", "embed",
    "form", "audio", "video", "link", "meta", "title", "noscript", "template",
    "select", "option", "textarea", "button", "input"
};
const char* const BLOCK_TAGS[] = {
    "p", "h1", "h2", "h3", "h4", "h5", "h6", "li", "blockquote", "div",
    "section", "article", "pre", "td", "th", "dt", "dd", "caption",
    "figcaption", "tr", "table", "ol", "ul", "dl", "figure", "header",
    "footer", "aside", "nav", "main", "body", "address", "center", "hr"
};

char16_t normalizeChar(char16_t c) {
    if (c == 0x00A0 || c == 0x2000 || c == 0x2001 || c == 0x2002 ||
        c == 0x2003 || c == 0x2004 || c == 0x2005 || c == 0x2006 ||
        c == 0x2007 || c == 0x2008 || c == 0x2009 || c == 0x200A ||
        c == 0x202F || c == 0x205F || c == 0x3000 || c == u'\t' ||
        c == u'\r' || c == u'\n')
        return u' ';
    if (c < 0x20) return 0;
    return c;
}

U16String escapeHtmlText(const U16String& s) {
    U16String out;
    out.reserve(s.size());
    for (size_t i = 0; i < s.size(); ++i) {
        char16_t c = s[i];
        if (c == u'&') out += u"&amp;";
        else if (c == u'<') out += u"&lt;";
        else if (c == u'>') out += u"&gt;";
        else if (c == u'"') out += u"&quot;";
        else out.push_back(c);
    }
    return out;
}

void trimTrailingHtmlSpaces(U16String& html) {
    while (!html.empty()) {
        // skip trailing closing tags
        if (html.size() >= 4 && html.substr(html.size() - 4) == u"</b>") {
            html.resize(html.size() - 4);
            continue;
        }
        if (html.size() >= 4 && html.substr(html.size() - 4) == u"</i>") {
            html.resize(html.size() - 4);
            continue;
        }
        if (html.size() >= 4 && html.substr(html.size() - 4) == u"</u>") {
            html.resize(html.size() - 4);
            continue;
        }
        if (html.size() >= 5 && html.substr(html.size() - 5) == u"</sub>") {
            html.resize(html.size() - 5);
            continue;
        }
        if (html.size() >= 5 && html.substr(html.size() - 5) == u"</sup>") {
            html.resize(html.size() - 5);
            continue;
        }
        if (html.size() >= 4 && html.substr(html.size() - 4) == u"</s>") {
            html.resize(html.size() - 4);
            continue;
        }
        if (html.size() >= 6 && html.substr(html.size() - 6) == u"&nbsp;") {
            html.resize(html.size() - 6);
            continue;
        }
        char16_t last = html[html.size() - 1];
        if (last == u' ' || last == u'\t' || last == u'\r' || last == u'\n') {
            html.resize(html.size() - 1);
            continue;
        }
        break;
    }
}

struct Builder {
    std::vector<Paragraph>* out;
    int chapterIndex;
    int64_t* cursor;
    U16String plain;
    U16String html;
    bool headingBold;
    bool lastWasSpace;

    Builder(std::vector<Paragraph>* o, int ch, int64_t* cur)
        : out(o), chapterIndex(ch), cursor(cur), headingBold(false), lastWasSpace(false) {}

    void addText(const U16String& text) {
        for (size_t i = 0; i < text.size(); ++i) {
            char16_t c = normalizeChar(text[i]);
            if (c == 0) continue;
            if (c == u' ') {
                if (plain.empty() || lastWasSpace) continue;
                plain.push_back(u' ');
                html.push_back(u' ');
                lastWasSpace = true;
            } else {
                plain.push_back(c);
                html += escapeHtmlText(U16String(1, c));
                lastWasSpace = false;
            }
        }
    }

    void flush() {
        while (!plain.empty() && plain[plain.size() - 1] == u' ') plain.resize(plain.size() - 1);
        trimTrailingHtmlSpaces(html);
        if (plain.empty()) { html.clear(); lastWasSpace = false; return; }
        Paragraph p;
        p.offset = *cursor;
        p.plain = plain;
        p.html = html;
        p.chapterIndex = chapterIndex;
        if (headingBold) p.html = u"<b>" + p.html + u"</b>";
        out->push_back(p);
        *cursor += (int64_t)p.plain.size() + 1;
        plain.clear();
        html.clear();
        lastWasSpace = false;
    }

    void walk(const XmlNode& node, const char* inlineTag = 0) {
        if (node.isText) { addText(node.text); return; }
        const std::string& tag = node.tag;
        if (inList(SKIP_TAGS, sizeof(SKIP_TAGS) / sizeof(SKIP_TAGS[0]), tag)) return;

        bool isBlock = inList(BLOCK_TAGS, sizeof(BLOCK_TAGS) / sizeof(BLOCK_TAGS[0]), tag);
        if (isBlock) flush();

        const char16_t* open = 0;
        const char16_t* close = 0;
        if (tag == "b" || tag == "strong") { open = u"<b>"; close = u"</b>"; }
        else if (tag == "i" || tag == "em") { open = u"<i>"; close = u"</i>"; }
        else if (tag == "u") { open = u"<u>"; close = u"</u>"; }
        else if (tag == "sub") { open = u"<sub>"; close = u"</sub>"; }
        else if (tag == "sup") { open = u"<sup>"; close = u"</sup>"; }
        else if (tag == "s" || tag == "strike" || tag == "del") { open = u"<s>"; close = u"</s>"; }

        if (tag == "br") {
            if (!plain.empty()) { html += u"<br/>"; }
            return;
        }
        if (tag == "img") {
            addText(decodeXmlEntities(node.attrValue("alt")));
            return;
        }
        if (tag == "hr") {
            flush();
            return;
        }
        bool prevBold = headingBold;
        if (tag == "h1" || tag == "h2" || tag == "h3" || tag == "h4" || tag == "h5" || tag == "h6")
            headingBold = true;
        if (open) html += open;
        for (size_t i = 0; i < node.children.size(); ++i)
            walk(node.children[i], open ? tag.c_str() : inlineTag);
        if (close) html += close;
        headingBold = prevBold;
        (void)inlineTag;

        if (isBlock) flush();
    }
};

} // namespace

void xhtmlBodyToParagraphs(const XmlNode& body, std::vector<Paragraph>& out,
                           int chapterIndex, int64_t* cursor) {
    Builder b(&out, chapterIndex, cursor);
    b.walk(body);
    b.flush();
}

} // namespace epubcore
