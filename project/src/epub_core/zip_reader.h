#ifndef EPUB_CORE_ZIP_READER_H
#define EPUB_CORE_ZIP_READER_H

#include <stdint.h>
#include <string>
#include <vector>

namespace epubcore {

struct ZipEntry {
    std::string name;
    uint16_t flags;
    uint16_t method;
    uint32_t crc32;
    uint32_t compressedSize;
    uint32_t uncompressedSize;
    uint32_t localHeaderOffset;
};

class ZipReader {
public:
    bool open(const std::string& path, std::string* err = 0);
    bool openBytes(const std::string& bytes, std::string* err = 0);
    const std::vector<ZipEntry>& entries() const { return m_entries; }
    const ZipEntry* findEntry(const std::string& name) const;
    bool readEntry(const std::string& name, std::string& out, std::string* err = 0) const;
    bool readEntry(const ZipEntry& e, std::string& out, std::string* err = 0) const;
    bool hasEntry(const std::string& name) const { return findEntry(name) != 0; }

private:
    std::string m_data;
    std::vector<ZipEntry> m_entries;
};

uint32_t crc32Compute(const unsigned char* data, size_t len);
std::string zipBaseName(const std::string& path);
std::string zipJoin(const std::string& base, const std::string& rel);

} // namespace epubcore

#endif
