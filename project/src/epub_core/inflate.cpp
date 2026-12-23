#include "inflate.h"

#include <cstring>

namespace epubcore {

namespace {

const size_t MAX_OUTPUT = 32u * 1024u * 1024u;

struct BitReader {
    const unsigned char* data;
    size_t size;
    size_t bytePos;
    unsigned bitBuf;
    int bitCnt;

    BitReader(const unsigned char* d, size_t n)
        : data(d), size(n), bytePos(0), bitBuf(0), bitCnt(0) {}

    bool need(int n) {
        while (bitCnt < n) {
            if (bytePos >= size) return false;
            bitBuf |= (unsigned)data[bytePos++] << bitCnt;
            bitCnt += 8;
        }
        return true;
    }
    bool readBits(int n, unsigned& val) {
        if (!need(n)) return false;
        val = bitBuf & ((1u << n) - 1u);
        bitBuf >>= n;
        bitCnt -= n;
        return true;
    }
    void alignByte() {
        bitBuf = 0;
        bitCnt = 0;
    }
    bool readAligned16(unsigned& val) {
        if (bytePos + 2 > size) return false;
        val = (unsigned)data[bytePos] | ((unsigned)data[bytePos + 1] << 8);
        bytePos += 2;
        return true;
    }
    bool readAlignedBytes(std::string& out, size_t n) {
        if (bytePos + n > size || out.size() + n > MAX_OUTPUT) return false;
        out.append(reinterpret_cast<const char*>(data + bytePos), n);
        bytePos += n;
        return true;
    }
};

struct Huffman {
    int count[16];
    int symbol[288];

    bool build(const unsigned char* lengths, int n) {
        std::memset(count, 0, sizeof(count));
        for (int i = 0; i < n; ++i) {
            if (lengths[i] > 15) return false;
            ++count[lengths[i]];
        }
        count[0] = 0;
        int offs[16];
        offs[1] = 0;
        for (int b = 1; b < 15; ++b) offs[b + 1] = offs[b] + count[b];
        for (int i = 0; i < n; ++i) {
            if (lengths[i]) symbol[offs[lengths[i]]++] = i;
        }
        return true;
    }

    bool decode(BitReader& br, int& sym) const {
        int code = 0;
        int first = 0;
        int index = 0;
        for (int len = 1; len <= 15; ++len) {
            unsigned bit;
            if (!br.readBits(1, bit)) return false;
            code |= (int)bit;
            int cnt = count[len];
            if (code - cnt < first) {
                sym = symbol[index + (code - first)];
                return true;
            }
            index += cnt;
            first = (first + cnt) << 1;
            code <<= 1;
        }
        return false;
    }
};

const unsigned short LEN_BASE[29] = {
    3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31,
    35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258
};
const unsigned char LEN_EXTRA[29] = {
    0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2,
    3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0
};
const unsigned short DIST_BASE[30] = {
    1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193,
    257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577
};
const unsigned char DIST_EXTRA[30] = {
    0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
    7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13
};
const unsigned char CL_ORDER[19] = {
    16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15
};

bool buildFixed(Huffman& lit, Huffman& dist) {
    unsigned char l[288], d[32];
    for (int i = 0; i < 288; ++i) l[i] = (unsigned char)(i < 144 ? 8 : i < 256 ? 9 : i < 280 ? 7 : 8);
    for (int i = 0; i < 32; ++i) d[i] = 5;
    return lit.build(l, 288) && dist.build(d, 32);
}

bool buildDynamic(BitReader& br, Huffman& lit, Huffman& dist) {
    unsigned hlit, hdist, hclen;
    if (!br.readBits(5, hlit) || !br.readBits(5, hdist) || !br.readBits(4, hclen)) return false;
    hlit += 257;
    hdist += 1;
    hclen += 4;
    if (hlit > 286 || hdist > 30) return false;
    unsigned char cl[19];
    std::memset(cl, 0, sizeof(cl));
    for (unsigned i = 0; i < hclen; ++i) {
        unsigned v;
        if (!br.readBits(3, v)) return false;
        cl[CL_ORDER[i]] = (unsigned char)v;
    }
    Huffman clTree;
    if (!clTree.build(cl, 19)) return false;

    unsigned char lengths[286 + 30];
    std::memset(lengths, 0, sizeof(lengths));
    unsigned total = hlit + hdist;
    unsigned i = 0;
    while (i < total) {
        int sym;
        if (!clTree.decode(br, sym)) return false;
        if (sym < 16) {
            lengths[i++] = (unsigned char)sym;
        } else if (sym == 16) {
            unsigned rep;
            if (!br.readBits(2, rep)) return false;
            if (i == 0) return false;
            rep += 3;
            unsigned char prev = lengths[i - 1];
            if (i + rep > total) return false;
            while (rep--) lengths[i++] = prev;
        } else if (sym == 17) {
            unsigned rep;
            if (!br.readBits(3, rep)) return false;
            rep += 3;
            if (i + rep > total) return false;
            while (rep--) lengths[i++] = 0;
        } else if (sym == 18) {
            unsigned rep;
            if (!br.readBits(7, rep)) return false;
            rep += 11;
            if (i + rep > total) return false;
            while (rep--) lengths[i++] = 0;
        } else {
            return false;
        }
    }
    return lit.build(lengths, (int)hlit) && dist.build(lengths + hlit, (int)hdist);
}

} // namespace

bool inflateRaw(const unsigned char* src, size_t srcLen, std::string& out, std::string* err) {
    if (!src && srcLen) return false;
    out.clear();
    BitReader br(src, srcLen);
    unsigned bfinal = 0;
    do {
        unsigned btype;
        if (!br.readBits(1, bfinal) || !br.readBits(2, btype)) {
            if (err) *err = "truncated deflate header";
            return false;
        }
        if (btype == 0) {
            br.alignByte();
            unsigned len, nlen;
            if (!br.readAligned16(len) || !br.readAligned16(nlen) || (len ^ nlen) != 0xFFFFu) {
                if (err) *err = "bad stored block";
                return false;
            }
            if (!br.readAlignedBytes(out, len)) {
                if (err) *err = "stored block exceeds limit or input";
                return false;
            }
        } else if (btype == 1 || btype == 2) {
            Huffman lit, dist;
            if (btype == 1) {
                if (!buildFixed(lit, dist)) return false;
            } else if (!buildDynamic(br, lit, dist)) {
                if (err) *err = "bad dynamic huffman table";
                return false;
            }
            bool endBlock = false;
            while (!endBlock) {
                int sym;
                if (!lit.decode(br, sym)) {
                    if (err) *err = "truncated literal stream";
                    return false;
                }
                if (sym < 256) {
                    if (out.size() >= MAX_OUTPUT) { if (err) *err = "output too large"; return false; }
                    out.push_back((char)sym);
                } else if (sym == 256) {
                    endBlock = true;
                } else {
                    int li = sym - 257;
                    if (li < 0 || li >= 29) { if (err) *err = "invalid length symbol"; return false; }
                    unsigned extra;
                    if (!br.readBits(LEN_EXTRA[li], extra)) return false;
                    size_t length = LEN_BASE[li] + extra;
                    int dsym;
                    if (!dist.decode(br, dsym) || dsym >= 30) {
                        if (err) *err = "invalid distance symbol";
                        return false;
                    }
                    if (!br.readBits(DIST_EXTRA[dsym], extra)) return false;
                    size_t distance = DIST_BASE[dsym] + extra;
                    if (distance > out.size() || out.size() + length > MAX_OUTPUT) {
                        if (err) *err = "invalid back-reference";
                        return false;
                    }
                    size_t start = out.size() - distance;
                    for (size_t k = 0; k < length; ++k) out.push_back(out[start + k]);
                }
            }
        } else {
            if (err) *err = "reserved deflate block type";
            return false;
        }
    } while (!bfinal);
    return true;
}

} // namespace epubcore
