"""Repack an unsigned, development-mode BAR with modified QML assets / rebuilt Reader10.so.

Usage:
    python project/tools/repack_bar.py [--reader-so path/to/Reader10.so] [--out build/Reader10Pro_epub_unsigned.bar]

Note: original AUTHOR/RDK signatures are removed because modified assets invalidate them.
The resulting BAR installs only on a BB10 device in Development Mode (or with your own
debug token / signing keys).
"""
import argparse
import base64
import hashlib
import os
import re
import shutil
import sys
import tempfile
import zipfile

PROJECT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = os.path.join(PROJECT, "native")       # exact BAR payload mirror
ASSETS = os.path.join(PROJECT, "assets")     # edited QML sources
REMOVE_SIG = [
    "META-INF/AUTHOR.SF", "META-INF/AUTHOR.EC",
    "META-INF/RDK.SF", "META-INF/RDK.EC",
]


def digest(data):
    return base64.urlsafe_b64encode(hashlib.sha512(data).digest()).decode("ascii").rstrip("=")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--reader-so", help="path to ARM Reader10.so built with BB10 NDK")
    ap.add_argument("--out", default=os.path.join(os.path.dirname(PROJECT), "build",
                                                  "Reader10Pro_epub_unsigned.bar"))
    args = ap.parse_args()

    tmp = tempfile.mkdtemp(prefix="bar_repack_")
    try:
        stage = os.path.join(tmp, "stage")
        shutil.copytree(BASE, stage)

        # Overlay edited QML/JS assets
        for dirpath, _, filenames in os.walk(ASSETS):
            rel_dir = os.path.relpath(dirpath, ASSETS)
            tgt_dir = os.path.join(stage, "assets", rel_dir)
            os.makedirs(tgt_dir, exist_ok=True)
            for fn in filenames:
                shutil.copy2(os.path.join(dirpath, fn), os.path.join(tgt_dir, fn))

        # Overlay BAR descriptor (Qnx/Elf entry point) and rebuilt ARM native library
        desc = os.path.join(PROJECT, "bar-descriptor.xml")
        if os.path.isfile(desc):
            shutil.copy2(desc, os.path.join(stage, "bar-descriptor.xml"))
        if args.reader_so:
            shutil.copy2(args.reader_so, os.path.join(stage, "Reader10.so"))

        # Remove original signatures
        for rel in REMOVE_SIG:
            p = os.path.join(stage, *rel.split("/"))
            if os.path.exists(p):
                os.remove(p)

        # Recompute manifest digests
        mf_path = os.path.join(stage, "META-INF", "MANIFEST.MF")
        with open(mf_path, "r", encoding="utf-8-sig") as f:
            manifest = f.read()
        manifest = re.sub(r"^Application-Development-Mode:.*$",
                          "Application-Development-Mode: true", manifest, flags=re.M)
        manifest = re.sub(r"^Entry-Point-Type:.*$",
                          "Entry-Point-Type: Qnx/Elf", manifest, flags=re.M)
        count = [0]
        def repl(m):
            rel = m.group(1)
            parts = rel.split("/")
            local = parts[1:] if parts[0] == "native" else parts
            p = os.path.join(stage, *local)
            if not os.path.isfile(p):
                raise RuntimeError("manifest references missing asset: " + rel)
            count[0] += 1
            return ("Archive-Asset-Name: %s\nArchive-Asset-SHA-512-Digest: %s"
                    % (rel, digest(open(p, "rb").read())))
        manifest = re.sub(r"Archive-Asset-Name: (.+?)\r?\nArchive-Asset-SHA-512-Digest: \S+",
                          repl, manifest)
        with open(mf_path, "w", encoding="utf-8", newline="\n") as f:
            f.write(manifest)

        out = os.path.abspath(args.out)
        os.makedirs(os.path.dirname(out), exist_ok=True)
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
            z.write(mf_path, "META-INF/MANIFEST.MF")
            for dirpath, _, filenames in os.walk(stage):
                for fn in sorted(filenames):
                    p = os.path.join(dirpath, fn)
                    rel = os.path.relpath(p, stage).replace("\\", "/")
                    if rel == "META-INF/MANIFEST.MF":
                        continue
                    # BAR asset paths are rooted under native/
                    bar_path = rel if rel.startswith("META-INF/") else "native/" + rel
                    z.write(p, bar_path)
        print("Wrote %s (%d bytes, %d manifest entries updated)" %
              (out, os.path.getsize(out), count[0]))
        print("Unsigned BAR: install on a BB10 device in Development Mode.")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == "__main__":
    main()
