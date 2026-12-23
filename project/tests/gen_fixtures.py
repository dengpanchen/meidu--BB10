"""Generate EPUB2/EPUB3 and negative test fixtures for epub_core_test."""
import os
import zipfile
import struct

HERE = os.path.dirname(os.path.abspath(__file__))
FIX = os.path.join(HERE, "fixtures")
os.makedirs(FIX, exist_ok=True)

MIMETYPE = "application/epub+zip"
CONTAINER = """<?xml version="1.0" encoding="UTF-8"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
  <rootfiles><rootfile full-path="{opf}" media-type="application/oebps-package+xml"/></rootfiles>
</container>
"""

CH1 = """<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml">
<head><title>Chapter 1</title><style>body{color:red}</style><script>alert('x')</script></head>
<body>
  <h1>First Chapter</h1>
  <p>Hello &amp; welcome to <b>EPUB</b> &lt;reader&gt; with <i>inline</i> formatting.</p>
  <p>Entities: &nbsp;&mdash; &ldquo;quotes&rdquo; &#x4E2D;&#25991; &copy; 2026.</p>
  <p><img src="x.png" alt="cover image"/><br/>Line after break.</p>
  <div><span style="color:red">Nested</span> <strong><em>deep</em></strong> text.</div>
</body></html>
"""

CH2 = """<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml"><head><title>第二章</title></head>
<body>
  <h2>第二章 中文测试</h2>
  <p>这是一段中文正文，包含水果表情 😀 和标点，用于验证 UTF-16 偏移。</p>
  <p>SearchTarget 出现在这里，也在第一章里没有。</p>
</body></html>
"""

OPF2 = """<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="2.0" unique-identifier="BookId">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>EPUB2 Fixture Book</dc:title>
    <dc:identifier id="BookId">urn:uuid:1234</dc:identifier>
  </metadata>
  <manifest>
    <item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/>
    <item id="ch1" href="ch1.xhtml" media-type="application/xhtml+xml"/>
    <item id="ch2" href="ch2.xhtml" media-type="application/xhtml+xml"/>
  </manifest>
  <spine toc="ncx"><itemref idref="ch1"/><itemref idref="ch2"/></spine>
</package>
"""

NCX2 = """<?xml version="1.0" encoding="UTF-8"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">
  <navMap>
    <navPoint id="np1" playOrder="1"><navLabel><text>First Chapter</text></navLabel><content src="ch1.xhtml#top"/></navPoint>
    <navPoint id="np2" playOrder="2"><navLabel><text>第二章 中文测试</text></navLabel><content src="ch2.xhtml"/></navPoint>
  </navMap>
</ncx>
"""

OPF3 = """<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="BookId">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:title>EPUB3 Fixture Book</dc:title></metadata>
  <manifest>
    <item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
    <item id="ch1" href="text/ch1.xhtml" media-type="application/xhtml+xml"/>
    <item id="ch2" href="text/ch2.xhtml" media-type="application/xhtml+xml"/>
    <item id="css" href="style.css" media-type="text/css"/>
  </manifest>
  <spine><itemref idref="ch1"/><itemref idref="ch2"/><itemref idref="nav" linear="no"/></spine>
</package>
"""

NAV3 = """<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
<body>
  <nav epub:type="toc" id="toc"><h1>Contents</h1><ol>
    <li><a href="text/ch1.xhtml">First Chapter</a></li>
    <li><a href="text/ch2.xhtml#s1">第二章 中文测试</a></li>
  </ol></nav>
</body></html>
"""


def add_mimetype(z):
    zi = zipfile.ZipInfo("mimetype")
    zi.compress_type = zipfile.ZIP_STORED
    z.writestr(zi, MIMETYPE)


def write_epub2(path):
    with zipfile.ZipFile(path, "w") as z:
        add_mimetype(z)
        z.writestr("META-INF/container.xml", CONTAINER.format(opf="OEBPS/content.opf"),
                   compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/content.opf", OPF2, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/toc.ncx", NCX2, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/ch1.xhtml", CH1, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/ch2.xhtml", CH2, compress_type=zipfile.ZIP_DEFLATED)


def write_epub3(path):
    with zipfile.ZipFile(path, "w") as z:
        add_mimetype(z)
        z.writestr("META-INF/container.xml", CONTAINER.format(opf="EPUB/package.opf"),
                   compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("EPUB/package.opf", OPF3, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("EPUB/nav.xhtml", NAV3, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("EPUB/text/ch1.xhtml", CH1, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("EPUB/text/ch2.xhtml", CH2, compress_type=zipfile.ZIP_DEFLATED)
        z.writestr("EPUB/style.css", "body { color: red; }", compress_type=zipfile.ZIP_STORED)


def patch_byte(path, old, new, occurrence=0):
    data = bytearray(open(path, "rb").read())
    idx = -1
    for _ in range(occurrence + 1):
        idx = data.find(old, idx + 1)
        if idx < 0:
            raise RuntimeError("pattern not found")
    data[idx] = new
    open(path, "wb").write(data)


def make_negative():
    src = os.path.join(FIX, "epub2.epub")
    # bad CRC: corrupt compressed payload byte of ch2.xhtml (before its central dir CRC)
    bad_crc = os.path.join(FIX, "bad_crc.epub")
    data = bytearray(open(src, "rb").read())
    pos = data.find(b"SearchTarget")
    if pos < 0:
        # compressed bytes do not contain literal; flip a byte inside the deflate payload
        pos = data.find(b"PK\x03\x04", data.find(b"ch2.xhtml") + 10) + 40
    data[pos] ^= 0x01
    open(bad_crc, "wb").write(data)

    # encrypted flag: set general-purpose bit 0 in first central directory entry
    encrypted = os.path.join(FIX, "encrypted.epub")
    data = bytearray(open(src, "rb").read())
    cd = data.find(b"PK\x01\x02")
    assert cd >= 0
    data[cd + 8] |= 0x01
    open(encrypted, "wb").write(data)

    # path traversal entry
    traversal = os.path.join(FIX, "traversal.epub")
    with zipfile.ZipFile(traversal, "w") as z:
        add_mimetype(z)
        z.writestr("META-INF/container.xml", CONTAINER.format(opf="content.opf"))
        z.writestr("../evil.txt", "should be rejected")


if __name__ == "__main__":
    write_epub2(os.path.join(FIX, "epub2.epub"))
    write_epub3(os.path.join(FIX, "epub3.epub"))
    make_negative()
    for f in sorted(os.listdir(FIX)):
        print(f, os.path.getsize(os.path.join(FIX, f)))
