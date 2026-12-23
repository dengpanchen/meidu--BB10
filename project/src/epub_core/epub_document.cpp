#include "epub_document.h"
#include "xml_util.h"
#include "xhtml_to_html.h"

#include <algorithm>
#include <cctype>
#include <cstring>
#include <map>

namespace epubcore {

namespace {

std::string percentDecode(const std::string& s) {
    std::string out;
    out.reserve(s.size());
    for (size_t i = 0; i < s.size(); ++i) {
        if (s[i] == '%' && i + 2 < s.size() && std::isxdigit((unsigned char)s[i + 1]) &&
            std::isxdigit((unsigned char)s[i + 2])) {
            auto hex = [](char c) -> int {
                return c >= '0' && c <= '9' ? c - '0' : (c >= 'a' && c <= 'f' ? c - 'a' + 10 : c - 'A' + 10);
            };
            out.push_back((char)((hex(s[i + 1]) << 4) | hex(s[i + 2])));
            i += 2;
        } else out.push_back(s[i]);
    }
    return out;
}

std::string dirOf(const std::string& path) {
    size_t slash = path.rfind('/');
    return slash == std::string::npos ? std::string() : path.substr(0, slash);
}

std::string stripFragment(const std::string& s) {
    size_t hash = s.find('#');
    return hash == std::string::npos ? s : s.substr(0, hash);
}

std::string resolveRef(const std::string& baseFile, const std::string& href) {
    std::string h = stripFragment(percentDecode(href));
    if (h.empty()) return std::string();
    if (h[0] == '/') return zipJoin(std::string(), h.substr(1));
    return zipJoin(dirOf(baseFile), h);
}

bool hasToken(const U16String& list, const char* token) {
    U16String t = asciiToU16(token);
    size_t pos = 0;
    while (pos < list.size()) {
        size_t end = list.find(u' ', pos);
        if (end == std::string::npos) end = list.size();
        if (list.substr(pos, end - pos) == t) return true;
        pos = end + 1;
    }
    return false;
}

bool isHtmlMedia(const std::string& type, const std::string& href) {
    std::string t = type;
    for (size_t i = 0; i < t.size(); ++i)
        if (t[i] >= 'A' && t[i] <= 'Z') t[i] = (char)(t[i] - 'A' + 'a');
    if (t.find("xhtml") != std::string::npos || t.find("html") != std::string::npos) return true;
    std::string h = href;
    for (size_t i = 0; i < h.size(); ++i)
        if (h[i] >= 'A' && h[i] <= 'Z') h[i] = (char)(h[i] - 'A' + 'a');
    return h.size() >= 5 && (h.substr(h.size() - 5) == ".xhtml" ||
                             h.substr(h.size() - 5) == ".html" ||
                             h.substr(h.size() - 4) == ".htm");
}

U16String shortTitle(const U16String& s, size_t maxLen = 60) {
    U16String t;
    for (size_t i = 0; i < s.size() && t.size() < maxLen; ++i) {
        char16_t c = s[i];
        if (c != u'\n' && c != u'\r' && c != u'\t') t.push_back(c);
    }
    return t;
}

} // namespace

bool EpubDocument::load(const std::string& path, std::string* err) {
    m_title.clear();
    m_paragraphs.clear();
    m_toc.clear();
    m_chapterStarts.clear();
    m_chapterNames.clear();
    m_cursor = 0;

    ZipReader zip;
    if (!zip.open(path, err)) return false;
    std::string mime;
    if (zip.readEntry("mimetype", mime)) {
        if (mime.compare(0, 20, "application/epub+zip") != 0) {
            if (err) *err = "invalid EPUB mimetype";
            return false;
        }
    }
    std::string opfPath;
    if (!parseContainer(zip, opfPath, err)) return false;
    return buildContent(zip, opfPath, err);
}

bool EpubDocument::parseContainer(const ZipReader& zip, std::string& opfPath, std::string* err) const {
    std::string bytes;
    if (!zip.readEntry("META-INF/container.xml", bytes, err)) return false;
    XmlNode root;
    if (!parseXmlBytes(bytes, root, err)) return false;
    std::vector<const XmlNode*> roots;
    root.collectDescendants("rootfile", roots);
    for (size_t i = 0; i < roots.size(); ++i) {
        U16String full = roots[i]->attrValue("full-path");
        if (!full.empty()) {
            opfPath = u16ToUtf8(full);
            return true;
        }
    }
    if (err) *err = "container.xml has no rootfile";
    return false;
}

int EpubDocument::spineIndexOf(const std::vector<std::string>& spineHref, const std::string& href) const {
    std::string target = stripFragment(href);
    for (size_t i = 0; i < spineHref.size(); ++i) {
        if (spineHref[i] == target) return (int)i;
        // match by basename when directories differ slightly
        if (zipBaseName(spineHref[i]) == zipBaseName(target)) return (int)i;
    }
    return -1;
}

bool EpubDocument::buildContent(const ZipReader& zip, const std::string& opfPath, std::string* err) {
    std::string opfBytes;
    if (!zip.readEntry(opfPath, opfBytes, err)) return false;
    XmlNode opf;
    if (!parseXmlBytes(opfBytes, opf, err)) return false;

    const XmlNode* metadata = opf.findChild("metadata");
    if (metadata) {
        std::vector<const XmlNode*> titles;
        metadata->collectDescendants("title", titles);
        if (!titles.empty()) m_title = u16ToUtf8(titles[0]->flatText());
    }

    std::map<std::string, std::string> manifestHrefById;
    std::map<std::string, std::string> manifestTypeById;
    std::map<std::string, std::string> manifestPropsById;
    const XmlNode* manifest = opf.findChild("manifest");
    if (manifest) {
        for (size_t i = 0; i < manifest->children.size(); ++i) {
            const XmlNode& item = manifest->children[i];
            if (item.isText || item.tag != "item") continue;
            std::string id = u16ToUtf8(item.attrValue("id"));
            std::string href = resolveRef(opfPath, u16ToUtf8(item.attrValue("href")));
            if (id.empty() || href.empty()) continue;
            manifestHrefById[id] = href;
            manifestTypeById[id] = u16ToUtf8(item.attrValue("media-type"));
            manifestPropsById[id] = u16ToUtf8(item.attrValue("properties"));
        }
    }

    const XmlNode* spine = opf.findChild("spine");
    if (!spine) { if (err) *err = "OPF has no spine"; return false; }
    std::string ncxId = u16ToUtf8(spine->attrValue("toc"));
    std::string ncxHref = ncxId.empty() ? std::string() : manifestHrefById[ncxId];
    std::string navHref;
    for (std::map<std::string, std::string>::const_iterator it = manifestPropsById.begin();
         it != manifestPropsById.end(); ++it) {
        if (hasToken(asciiToU16(it->second.c_str()), "nav") && manifestHrefById.count(it->first)) {
            navHref = manifestHrefById[it->first];
            break;
        }
    }

    std::vector<std::string> spineHref;
    std::vector<std::string> manifestHref;
    std::vector<std::string> manifestType;
    std::vector<std::string> manifestProps;
    for (size_t i = 0; i < spine->children.size(); ++i) {
        const XmlNode& ref = spine->children[i];
        if (ref.isText || ref.tag != "itemref") continue;
        std::string idref = u16ToUtf8(ref.attrValue("idref"));
        std::string linear = u16ToUtf8(ref.attrValue("linear"));
        if (linear == "no") continue;
        std::map<std::string, std::string>::const_iterator it = manifestHrefById.find(idref);
        if (it == manifestHrefById.end()) continue;
        std::string href = it->second;
        std::string type = manifestTypeById[idref];
        std::string props = manifestPropsById[idref];
        if (href == navHref) continue;
        int chapterIndex = (int)spineHref.size();
        m_chapterStarts.push_back(m_cursor);
        m_chapterNames.push_back(zipBaseName(href));
        spineHref.push_back(href);
        manifestHref.push_back(href);
        manifestType.push_back(type);
        manifestProps.push_back(props);
        if (!isHtmlMedia(type, href)) continue;
        std::string bytes;
        if (!zip.readEntry(href, bytes)) continue;
        XmlNode doc;
        if (!parseXmlBytes(bytes, doc)) continue;
        const XmlNode* body = doc.findChild("body");
        if (!body) continue;
        xhtmlBodyToParagraphs(*body, m_paragraphs, chapterIndex, &m_cursor);
    }

    buildToc(zip, opfPath, manifestHref, manifestType, manifestProps, ncxHref, navHref);
    return true;
}

void EpubDocument::buildToc(const ZipReader& zip, const std::string& opfPath,
                            const std::vector<std::string>& spineHref,
                            const std::vector<std::string>& /*manifestType*/,
                            const std::vector<std::string>& /*manifestProps*/,
                            const std::string& ncxHref,
                            const std::string& navHref) {
    (void)opfPath;
    // EPUB 3 navigation document
    if (!navHref.empty()) {
        std::string bytes;
        if (zip.readEntry(navHref, bytes)) {
            XmlNode navDoc;
            if (parseXmlBytes(bytes, navDoc)) {
                std::vector<const XmlNode*> navs;
                navDoc.collectDescendants("nav", navs);
                const XmlNode* tocNav = 0;
                for (size_t i = 0; i < navs.size(); ++i) {
                    U16String type = navs[i]->attrValue("type"); // epub:type (prefix stripped)
                    if (hasToken(type, "toc")) { tocNav = navs[i]; break; }
                }
                if (!tocNav && !navs.empty()) tocNav = navs[0];
                if (tocNav) {
                    std::vector<const XmlNode*> links;
                    tocNav->collectDescendants("a", links);
                    for (size_t i = 0; i < links.size(); ++i) {
                        std::string href = resolveRef(navHref, u16ToUtf8(links[i]->attrValue("href")));
                        int idx = spineIndexOf(spineHref, href);
                        if (idx < 0 || idx >= (int)m_chapterStarts.size()) continue;
                        TocEntry e;
                        e.title = shortTitle(links[i]->flatText());
                        e.offset = m_chapterStarts[idx];
                        e.spineIndex = idx;
                        m_toc.push_back(e);
                    }
                }
            }
        }
    }
    // EPUB 2 NCX
    if (m_toc.empty() && !ncxHref.empty()) {
        std::string ncxPath = ncxHref;
        if (!zip.hasEntry(ncxPath)) {
            for (size_t i = 0; i < zip.entries().size(); ++i) {
                const std::string& name = zip.entries()[i].name;
                if (name.size() >= 4 && name.substr(name.size() - 4) == ".ncx") {
                    ncxPath = name;
                    break;
                }
            }
        }
        {
            std::string bytes;
            if (zip.readEntry(ncxPath, bytes)) {
                XmlNode ncx;
                if (parseXmlBytes(bytes, ncx)) {
                    std::vector<const XmlNode*> points;
                    ncx.collectDescendants("navPoint", points);
                    for (size_t i = 0; i < points.size(); ++i) {
                        const XmlNode* label = points[i]->findChild("navLabel");
                        const XmlNode* content = points[i]->findChild("content");
                        if (!content) continue;
                        std::string href = resolveRef(ncxPath, u16ToUtf8(content->attrValue("src")));
                        int idx = spineIndexOf(spineHref, href);
                        if (idx < 0 || idx >= (int)m_chapterStarts.size()) continue;
                        TocEntry e;
                        e.title = label ? shortTitle(label->flatText()) : asciiToU16("Chapter");
                        e.offset = m_chapterStarts[idx];
                        e.spineIndex = idx;
                        m_toc.push_back(e);
                    }
                }
            }
        }
    }
    // Fallback: synthesize from spine order
    if (m_toc.empty()) {
        for (size_t i = 0; i < m_chapterStarts.size(); ++i) {
            TocEntry e;
            e.title = utf8ToU16(m_chapterNames[i]);
            e.offset = m_chapterStarts[i];
            e.spineIndex = (int)i;
            m_toc.push_back(e);
        }
    }
}

std::vector<SearchHit> EpubDocument::search(const U16String& word) const {
    return searchDocument(*this, word);
}

} // namespace epubcore
