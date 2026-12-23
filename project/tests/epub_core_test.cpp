#include "epub_core/epub_document.h"
#include "epub_core/types.h"
#include "epub_core/xml_util.h"
#include "epub_core/zip_reader.h"

#include <cstdio>
#include <cstdlib>
#include <string>
#include <vector>

using namespace epubcore;

static int failures = 0;
#define CHECK(cond) do { \
    if (!(cond)) { std::fprintf(stderr, "FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond); ++failures; } \
} while (0)

static std::string fixture(const char* name) {
    const char* dir = std::getenv("EPUB_FIXTURE_DIR");
    std::string base = dir ? std::string(dir) + "/" : std::string("project/tests/fixtures/");
    return base + name;
}

static U16String flatten(const DocumentModel& doc) {
    U16String all;
    const std::vector<Paragraph>& ps = doc.paragraphs();
    for (size_t i = 0; i < ps.size(); ++i) {
        CHECK(ps[i].offset == (int64_t)all.size());
        all += ps[i].plain;
        all += u'\n';
    }
    CHECK(doc.totalLength() == (int64_t)all.size());
    return all;
}

static void testZip() {
    ZipReader z;
    std::string err;
    CHECK(z.open(fixture("epub2.epub"), &err));
    CHECK(z.entries().size() == 6);
    std::string mime;
    CHECK(z.readEntry("mimetype", mime, &err));
    CHECK(mime == "application/epub+zip");
    std::string ch1;
    CHECK(z.readEntry("OEBPS/ch1.xhtml", ch1, &err));
    CHECK(ch1.find("First Chapter") != std::string::npos);
    CHECK(z.findEntry("oebps/CH1.XHTML") != 0);
    CHECK(!z.hasEntry("META-INF/missing.xml"));

    ZipReader bad;
    CHECK(bad.open(fixture("bad_crc.epub"), &err));
    bool badEntryRejected = false;
    for (size_t i = 0; i < bad.entries().size(); ++i) {
        std::string payload;
        if (!bad.readEntry(bad.entries()[i], payload, &err)) { badEntryRejected = true; break; }
    }
    CHECK(badEntryRejected);
    ZipReader enc;
    CHECK(!enc.open(fixture("encrypted.epub"), &err));
    ZipReader trav;
    CHECK(!trav.open(fixture("traversal.epub"), &err));
}

static void testXml() {
    std::string doc = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><root xmlns:a='urn:x'>"
                      "<a:item id='1'>&amp;&lt;&#x4E2D;&#26367;</a:item>"
                      "<![CDATA[<raw>]]><!-- comment --></root>";
    XmlNode root;
    std::string err;
    CHECK(parseXmlBytes(doc, root, &err));
    CHECK(root.tag == "root");
    const XmlNode* item = root.findChild("item");
    CHECK(item != 0);
    CHECK(item->attrValue("id") == u"1");
    CHECK(item->flatText() == u"&<中替");
    CHECK(root.flatText().find(u"<raw>") != U16String::npos);
}

static void testEpub2() {
    EpubDocument doc;
    std::string err;
    CHECK(doc.load(fixture("epub2.epub"), &err));
    CHECK(doc.title() == "EPUB2 Fixture Book");
    CHECK(doc.paragraphs().size() >= 8);
    U16String all = flatten(doc);
    CHECK(all.find(u"First Chapter") != U16String::npos);
    CHECK(all.find(u"Hello & welcome to EPUB <reader> with inline formatting.") != U16String::npos);
    CHECK(all.find(u"— “quotes” 中文 © 2026.") != U16String::npos);
    CHECK(all.find(u"cover image") != U16String::npos);
    CHECK(all.find(u"alert('x')") == U16String::npos);
    CHECK(all.find(u"color:red") == U16String::npos);
    CHECK(all.find(u"SearchTarget") != U16String::npos);
    CHECK(all.find(u"😀") != U16String::npos);

    // HTML sanitization: attributes stripped, inline formatting preserved
    CHECK(doc.paragraphs()[1].html.find(u"<b>EPUB</b>") != U16String::npos);
    CHECK(doc.paragraphs()[1].html.find(u"<i>inline</i>") != U16String::npos);
    CHECK(doc.paragraphs()[1].html.find(u"style=") == U16String::npos);
    CHECK(doc.paragraphs()[1].html.find(u"&lt;reader&gt;") != U16String::npos);

    // TOC maps to chapter start offsets
    CHECK(doc.toc().size() == 2);
    CHECK(doc.toc()[0].title == u"First Chapter");
    CHECK(doc.toc()[1].title == u"第二章 中文测试");
    CHECK(doc.toc()[0].offset == doc.paragraphs()[0].offset);
    for (size_t i = 0; i < doc.paragraphs().size(); ++i)
        if (doc.paragraphs()[i].chapterIndex == 1) {
            CHECK(doc.toc()[1].offset == doc.paragraphs()[i].offset);
            break;
        }

    // Search: offset must land on a case-insensitive match in flattened text
    std::vector<SearchHit> hits = doc.search(u"searchtarget");
    CHECK(hits.size() == 1);
    CHECK(hits[0].offset < (int64_t)all.size());
    CHECK(flatten(doc).substr(hits[0].offset, 12) == u"SearchTarget");
    CHECK(doc.search(u"EPUB").size() >= 1);
}

static void testEpub3() {
    EpubDocument doc;
    std::string err;
    CHECK(doc.load(fixture("epub3.epub"), &err));
    CHECK(doc.title() == "EPUB3 Fixture Book");
    U16String all = flatten(doc);
    CHECK(all.find(u"First Chapter") != U16String::npos);
    CHECK(all.find(u"第二章 中文测试") != U16String::npos);
    CHECK(doc.toc().size() == 2);
    CHECK(doc.toc()[0].title == u"First Chapter");
    CHECK(doc.toc()[1].title == u"第二章 中文测试");
    CHECK(doc.toc()[0].offset == 0);
    CHECK(doc.toc()[1].offset > 0);
    CHECK(doc.toc()[1].offset < doc.totalLength());
}

int main() {
    testZip();
    testXml();
    testEpub2();
    testEpub3();
    if (failures) {
        std::fprintf(stderr, "%d assertion(s) failed\n", failures);
        return 1;
    }
    std::printf("All epub_core tests passed.\n");
    return 0;
}
