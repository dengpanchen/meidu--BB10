"""Verify BAR manifest SHA-512 digests and presence of native/Reader10.so."""
import base64
import hashlib
import re
import sys
import zipfile

path = sys.argv[1]
with zipfile.ZipFile(path) as z:
    manifest = re.sub(r"\r?\n ", "", z.read("META-INF/MANIFEST.MF").decode("utf-8-sig"))
    entries = dict(re.findall(
        r"Archive-Asset-Name: (.+?)\r?\nArchive-Asset-SHA-512-Digest: (.+?)(?=\r?\n|$)",
        manifest))
    for name, digest in entries.items():
        calc = base64.urlsafe_b64encode(hashlib.sha512(z.read(name)).digest()).decode().rstrip("=")
        assert calc == digest, "digest mismatch: " + name
    assert "native/Reader10.so" in z.namelist(), "missing native/Reader10.so"
    print("BAR audit OK: %d manifest entries, %d zip entries" % (len(entries), len(z.infolist())))
