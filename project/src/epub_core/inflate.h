#ifndef EPUB_CORE_INFLATE_H
#define EPUB_CORE_INFLATE_H

#include <cstddef>
#include <string>

namespace epubcore {

// RFC 1951 raw DEFLATE decompression (no zlib dependency).
// Returns false on malformed data or when output exceeds 32 MiB.
bool inflateRaw(const unsigned char* src, size_t srcLen, std::string& out, std::string* err = 0);

} // namespace epubcore

#endif
