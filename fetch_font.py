#!/usr/bin/env python3
"""下載本書使用的宙黑體 (ZevHeiTC-N) 到 src/fonts/zev-hei-tc/，並以 SHA-256 驗證字型檔。"""

import hashlib
import sys
import urllib.request
from pathlib import Path

COMMIT = "00274ad1962268eb06743ba956e051d1345a0688"
BASE = f"https://raw.githubusercontent.com/chiron-fonts/zev-hei-tc/{COMMIT}/"
FONT_SHA256 = "12c65b4948bb04c96f5cbfb6f262667a976cb2b1cb0570c01a44851b0bd675ad"
DEST = Path(__file__).resolve().parent / "src" / "fonts" / "zev-hei-tc"


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def fetch(remote: str, local: Path) -> None:
    tmp = local.with_suffix(local.suffix + ".part")
    print(f"下載 {remote}")
    urllib.request.urlretrieve(BASE + remote, tmp)
    tmp.replace(local)


def main() -> int:
    DEST.mkdir(parents=True, exist_ok=True)
    font = DEST / "ZevHeiTC-N-VF.ttf"
    if font.exists() and sha256(font) == FONT_SHA256:
        print(f"字型已存在且驗證通過：{font}")
    else:
        fetch("VAR_TTF/ZevHeiTC-N-VF.ttf", font)
        if sha256(font) != FONT_SHA256:
            font.unlink()
            print("SHA-256 不符，已刪除下載的檔案", file=sys.stderr)
            return 1
        print(f"字型已下載並驗證：{font}")
    fetch("LICENSE.md", DEST / "LICENSE.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
