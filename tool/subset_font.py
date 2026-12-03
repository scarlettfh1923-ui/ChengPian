#!/usr/bin/env python3
"""Subset LXGW WenKai Lite to everyday writing coverage (GB2312 + typography)."""
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "third_party/fonts/LXGWWenKaiLite-Regular.ttf"
DST = ROOT / "assets/fonts/LXGWWenKaiLite-Regular.ttf"


def collect_unicodes() -> list[int]:
    chars: set[int] = set()
    for i in range(0x20, 0x180):
        chars.add(i)
    for start, end in [
        (0x2000, 0x206F),
        (0x2070, 0x209F),
        (0x2E00, 0x2E7F),
        (0x3000, 0x303F),
        (0xFE10, 0xFE1F),
        (0xFE30, 0xFE4F),
        (0xFE50, 0xFE6F),
        (0xFF00, 0xFFEF),
    ]:
        chars.update(range(start, end + 1))
    for b1 in range(0xA1, 0xF8):
        for b2 in range(0xA1, 0xFF):
            try:
                chars.add(ord(bytes([b1, b2]).decode("gb2312")))
            except UnicodeDecodeError:
                pass
    for path in ROOT.joinpath("lib").rglob("*.dart"):
        chars.update(ord(c) for c in path.read_text(encoding="utf-8", errors="ignore"))
    extras = "—–…·•※〇○●★☆■□▲△◆◇→←↑↓√×÷±℃°‰㎡§『』「」《》〈〉【】〔〕〖〗（）“”‘’"
    chars.update(ord(c) for c in extras)
    return sorted(u for u in chars if not (0xD800 <= u <= 0xDFFF) and u != 0)


def main() -> int:
    if not SRC.exists():
        print(f"missing full font: {SRC}", file=sys.stderr)
        return 1
    uni = ROOT / "tool" / "font-unicodes.txt"
    uni.write_text(",".join(f"U+{u:04X}" for u in collect_unicodes()) + "\n")
    subprocess.check_call([
        "pyftsubset",
        str(SRC),
        f"--unicodes-file={uni}",
        f"--output-file={DST}",
        "--no-hinting",
        "--layout-features=kern,liga,ccmp,locl,calt",
        "--notdef-glyph",
        "--notdef-outline",
        "--recommended-glyphs",
        "--name-IDs=*",
        "--name-legacy",
        "--name-languages=*",
    ])
    print(f"wrote {DST} ({DST.stat().st_size} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
