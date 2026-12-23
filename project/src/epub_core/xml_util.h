#ifndef EPUB_CORE_XML_UTIL_H
#define EPUB_CORE_XML_UTIL_H

#include "types.h"

#include <string>
#include <vector>

namespace epubcore {

struct XmlAttr {
    std::string name;   // local name (namespace prefix stripped)
    U16String value;
};

struct XmlNode {
    bool isText;
    std::string tag;    // local name for elements
    U16String text;     // text content for text nodes
    std::vector<XmlAttr> attrs;
    std::vector<XmlNode> children;

    XmlNode() : isText(false) {}

    const XmlAttr* attr(const std::string& name) const {
        for (size_t i = 0; i < attrs.size(); ++i)
            if (attrs[i].name == name) return &attrs[i];
        return 0;
    }
    U16String attrValue(const std::string& name) const {
        const XmlAttr* a = attr(name);
        return a ? a->value : U16String();
    }
    const XmlNode* findChild(const std::string& name) const {
        for (size_t i = 0; i < children.size(); ++i)
            if (!children[i].isText && children[i].tag == name) return &children[i];
        return 0;
    }
    void collectDescendants(const std::string& name, std::vector<const XmlNode*>& out) const {
        for (size_t i = 0; i < children.size(); ++i) {
            const XmlNode& c = children[i];
            if (!c.isText) {
                if (c.tag == name) out.push_back(&c);
                c.collectDescendants(name, out);
            }
        }
    }
    U16String flatText() const {
        U16String out = isText ? text : U16String();
        for (size_t i = 0; i < children.size(); ++i) out += children[i].flatText();
        return out;
    }
};

// Decodes XML entities; returns false on unrecognized entity (input kept as-is).
U16String decodeXmlEntities(const U16String& s);
bool parseXmlBytes(const std::string& bytes, XmlNode& root, std::string* err = 0);

} // namespace epubcore

#endif
