#ifndef EPUB_CORE_EPUB_DOCUMENT_H
#define EPUB_CORE_EPUB_DOCUMENT_H

#include "types.h"
#include "zip_reader.h"

namespace epubcore {

class EpubDocument : public DocumentModel {
public:
    bool load(const std::string& path, std::string* err = 0);
    const std::string& title() const { return m_title; }
    const std::vector<Paragraph>& paragraphs() const { return m_paragraphs; }
    int64_t totalLength() const { return m_cursor; }
    const std::vector<TocEntry>& toc() const { return m_toc; }
    std::vector<SearchHit> search(const U16String& word) const;

private:
    std::string m_title;
    std::vector<Paragraph> m_paragraphs;
    std::vector<TocEntry> m_toc;
    int64_t m_cursor;
    std::vector<int64_t> m_chapterStarts;
    std::vector<std::string> m_chapterNames;

    bool parseContainer(const ZipReader& zip, std::string& opfPath, std::string* err) const;
    bool buildContent(const ZipReader& zip, const std::string& opfPath, std::string* err);
    void buildToc(const ZipReader& zip, const std::string& opfPath,
                  const std::vector<std::string>& manifestHref,
                  const std::vector<std::string>& manifestType,
                  const std::vector<std::string>& manifestProps,
                  const std::string& ncxHref,
                  const std::string& navHref);
    int spineIndexOf(const std::vector<std::string>& spineHref, const std::string& href) const;
};

} // namespace epubcore

#endif
