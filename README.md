# 現代密碼學導論

以 Typst 撰寫的現代密碼學教科書。

## 下載

[下載最新版 PDF](https://github.com/chiwei085/cryptography/releases/latest/download/Modern-Cryptography.pdf)，歷來版本見 [Releases](https://github.com/chiwei085/cryptography/releases)。

## 編譯

需要 [Typst](https://typst.app) 0.13 以上與 Python 3。本書內文使用 Tamcy 的[宙黑體 ZevHeiTC-N](https://github.com/chiron-fonts/zev-hei-tc) (N 版可變字型，約 56 MiB)，字型不收錄在本專案，第一次編譯前先下載：

```sh
python3 fetch_font.py
```

腳本從上游固定版本 [`00274ad`](https://github.com/chiron-fonts/zev-hei-tc/tree/00274ad1962268eb06743ba956e051d1345a0688) 下載 `ZevHeiTC-N-VF.ttf` 與授權檔到 `src/fonts/zev-hei-tc/`，並以 SHA-256 驗證字型檔。接著編譯：

```sh
typst compile --ignore-system-fonts --font-path src/fonts --root src src/main.typ book.pdf
```

單章檢查也需加上 `--ignore-system-fonts --font-path src/fonts`。數學與等寬文字分別使用 Typst 內建的 New Computer Modern Math 與 DejaVu Sans Mono，排版不依賴本機安裝的字型。

## 授權

- 書的內容：[CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)，全文見 `LICENSE`
- 排版原始碼 `src/lib.typ`、`src/figs.typ`：MIT，見 `LICENSE-CODE`
- 宙黑體字型：SIL Open Font License 1.1，由 `fetch_font.py` 從上游下載，不隨本專案散布
