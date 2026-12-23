#include "zip_reader.h"
#include "inflate.h"

#include <algorithm>
#include <cstdio>
#include <cstring>

namespace epubcore {

using std::FILE;
using std::fopen;
using std::fseek;
using std::ftell;
using std::rewind;
using std::fread;
using std::fclose;

namespace {

uint16_t rd16(const unsigned char* p) {
    return (uint16_t)((uint16_t)p[0] | ((uint16_t)p[1] << 8));
}
uint32_t rd32(const unsigned char* p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}
std::string lowerAscii(const std::string& s) {
    std::string r(s);
    for (size_t i = 0; i < r.size(); ++i)
        if (r[i] >= 'A' && r[i] <= 'Z') r[i] = (char)(r[i] - 'A' + 'a');
    return r;
}
bool safePath(const std::string& name) {
    if (name.empty() || name[0] == '/' || name.find('\\') != std::string::npos) return false;
    size_t start = 0;
    while (start < name.size()) {
        size_t slash = name.find('/', start);
        std::string part = name.substr(start, slash == std::string::npos ? std::string::npos : slash - start);
        if (part == "..") return false;
        if (slash == std::string::npos) break;
        start = slash + 1;
    }
    return true;
}

} // namespace

uint32_t crc32Compute(const unsigned char* data, size_t len) {
    static uint32_t table[256];
    static bool init = false;
    if (!init) {
        for (uint32_t i = 0; i < 256; ++i) {
            uint32_t c = i;
            for (int k = 0; k < 8; ++k) c = (c & 1) ? (0xEDB88320u ^ (c >> 1)) : (c >> 1);
            table[i] = c;
        }
        init = true;
    }
    uint32_t c = 0xFFFFFFFFu;
    for (size_t i = 0; i < len; ++i) c = table[(c ^ data[i]) & 0xFFu] ^ (c >> 8);
    return c ^ 0xFFFFFFFFu;
}

std::string zipBaseName(const std::string& path) {
    size_t slash = path.rfind('/');
    return slash == std::string::npos ? path : path.substr(slash + 1);
}

std::string zipJoin(const std::string& base, const std::string& rel) {
    std::vector<std::string> parts;
    std::string src = base.empty() ? rel : base + "/" + rel;
    size_t start = 0;
    while (start <= src.size()) {
        size_t slash = src.find('/', start);
        std::string part = src.substr(start, slash == std::string::npos ? std::string::npos : slash - start);
        if (part.empty() || part == ".") { /* skip */ }
        else if (part == "..") { if (!parts.empty()) parts.pop_back(); }
        else parts.push_back(part);
        if (slash == std::string::npos) break;
        start = slash + 1;
    }
    std::string out;
    for (size_t i = 0; i < parts.size(); ++i) {
        if (i) out += '/';
        out += parts[i];
    }
    return out;
}

bool ZipReader::open(const std::string& path, std::string* err) {
    m_data.clear();
    m_entries.clear();
    FILE* f = std::fopen(path.c_str(), "rb");
    if (!f) { if (err) *err = "cannot open file"; return false; }
    if (std::fseek(f, 0, SEEK_END) != 0) { std::fclose(f); if (err) *err = "seek failed"; return false; }
    long sz = std::ftell(f);
    if (sz < 22 || sz > 512 * 1024 * 1024) { std::fclose(f); if (err) *err = "invalid file size"; return false; }
    std::rewind(f);
    m_data.resize((size_t)sz);
    size_t got = std::fread(&m_data[0], 1, (size_t)sz, f);
    std::fclose(f);
    if (got != (size_t)sz) { m_data.clear(); if (err) *err = "short read"; return false; }
    return openBytes(m_data, err);
}

bool ZipReader::openBytes(const std::string& bytes, std::string* err) {
    m_entries.clear();
    if (bytes.size() < 22) { if (err) *err = "not a zip archive"; return false; }
    const unsigned char* d = reinterpret_cast<const unsigned char*>(bytes.data());
    size_t n = bytes.size();
    size_t minEocd = n >= 22 + 65535 ? n - (22 + 65535) : 0;
    size_t eocd = std::string::npos;
    for (size_t i = n - 22; ; --i) {
        if (rd32(d + i) == 0x06054b50u) {
            uint16_t commentLen = rd16(d + i + 20);
            if (i + 22 + commentLen == n) { eocd = i; break; }
        }
        if (i == minEocd) break;
    }
    if (eocd == std::string::npos) { if (err) *err = "EOCD not found"; return false; }
    uint16_t total = rd16(d + eocd + 10);
    uint32_t cdSize = rd32(d + eocd + 12);
    uint32_t cdOff = rd32(d + eocd + 16);
    if ((uint64_t)cdOff + cdSize > n) { if (err) *err = "central directory out of range"; return false; }

    size_t pos = cdOff;
    for (uint16_t i = 0; i < total; ++i) {
        if (pos + 46 > n || rd32(d + pos) != 0x02014b50u) {
            if (err) *err = "bad central directory entry";
            return false;
        }
        uint16_t nameLen = rd16(d + pos + 28);
        uint16_t extraLen = rd16(d + pos + 30);
        uint16_t commentLen = rd16(d + pos + 32);
        if (pos + 46 + nameLen + extraLen + commentLen > n) {
            if (err) *err = "bad central directory entry length";
            return false;
        }
        ZipEntry e;
        e.flags = rd16(d + pos + 8);
        e.method = rd16(d + pos + 10);
        e.crc32 = rd32(d + pos + 16);
        e.compressedSize = rd32(d + pos + 20);
        e.uncompressedSize = rd32(d + pos + 24);
        e.localHeaderOffset = rd32(d + pos + 42);
        e.name.assign(reinterpret_cast<const char*>(d + pos + 46), nameLen);
        if (e.flags & 1) { if (err) *err = "encrypted zip entry"; return false; }
        if (!safePath(e.name)) { if (err) *err = "unsafe zip entry path"; return false; }
        m_entries.push_back(e);
        pos += 46 + nameLen + extraLen + commentLen;
    }
    return true;
}

const ZipEntry* ZipReader::findEntry(const std::string& name) const {
    for (size_t i = 0; i < m_entries.size(); ++i)
        if (m_entries[i].name == name) return &m_entries[i];
    std::string low = lowerAscii(name);
    for (size_t i = 0; i < m_entries.size(); ++i)
        if (lowerAscii(m_entries[i].name) == low) return &m_entries[i];
    return 0;
}

bool ZipReader::readEntry(const std::string& name, std::string& out, std::string* err) const {
    const ZipEntry* e = findEntry(name);
    if (!e) { if (err) *err = "entry not found: " + name; return false; }
    return readEntry(*e, out, err);
}

bool ZipReader::readEntry(const ZipEntry& e, std::string& out, std::string* err) const {
    const unsigned char* d = reinterpret_cast<const unsigned char*>(m_data.data());
    size_t n = m_data.size();
    if (e.localHeaderOffset + 30 > n || rd32(d + e.localHeaderOffset) != 0x04034b50u) {
        if (err) *err = "bad local header";
        return false;
    }
    uint16_t nameLen = rd16(d + e.localHeaderOffset + 26);
    uint16_t extraLen = rd16(d + e.localHeaderOffset + 28);
    size_t dataOff = (size_t)e.localHeaderOffset + 30 + nameLen + extraLen;
    if (dataOff + e.compressedSize > n) { if (err) *err = "compressed data out of range"; return false; }
    const unsigned char* src = d + dataOff;
    out.clear();
    if (e.method == 0) {
        out.assign(reinterpret_cast<const char*>(src), e.compressedSize);
    } else if (e.method == 8) {
        if (!inflateRaw(src, e.compressedSize, out, err)) return false;
    } else {
        if (err) *err = "unsupported compression method";
        return false;
    }
    if (out.size() != e.uncompressedSize ||
        crc32Compute(reinterpret_cast<const unsigned char*>(out.data()), out.size()) != e.crc32) {
        if (err) *err = "CRC or size mismatch";
        return false;
    }
    return true;
}

} // namespace epubcore
