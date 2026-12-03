#import "lib.typ": *

#let book-title = "現代密碼學導論"
#let book-author = "chiwei085"

#show: book.with(title: book-title, author: book-author)

#title-page(
  title: book-title,
  author: book-author,
  date: "2026",
)

#page(header: none, footer: none)[
  #v(1fr)
  #set text(size: 9pt, fill: muted)
  #set par(justify: false)
  © 2026 #book-author

  本書內容以 Creative Commons 姓名標示-非商業性-相同方式分享 4.0 國際授權條款 (CC BY-NC-SA 4.0) 釋出。授權條款全文見 #link("https://creativecommons.org/licenses/by-nc-sa/4.0/")。

  排版原始碼 (`lib.typ`、`figs.typ`) 以 MIT 授權釋出，詳見原始碼庫中的 `LICENSE-CODE` 檔案。
]

#[
  #set heading(numbering: none, outlined: false)

  = 前言

  人生有很多問題，只要不處理，就會變成很多尚未處理的問題。本書的誕生也是如此。那天我原本只是想買個燒臘便當，無奈麥當勞的門開著，彷彿已經替我做了決定。我也不是那麼不識趣的人，便掏出一枚硬幣，表示自己仍有選擇。回頭想想，所謂命運，大概就是硬幣還沒落地，人已經在排隊了。至於這和本書有什麼關係，目前仍是尚未處理的問題。

  寫作期間，我經常望著窗外，思考人類究竟為何需要密碼學。窗外的鴿子沒有回答，只是走了兩步，又走了兩步。牠顯然掌握某種我尚未理解的演算法，而且不打算公開原始碼。基於對智慧財產的尊重，此處不證明。

  本書採取循序漸進的安排，前面的內容放在前面，後面的內容則經過審慎考量，放在後面。每當一個問題看起來難以解決，就先假設另一個問題也很難解決，再畫幾支箭頭，把壓力轉交出去。這種精神在數學上稱為化約，在日常生活中通常需要另外開會。

  閱讀本書不需要特殊設備，一張能承受現實的椅子即可，有紙筆更佳。若遇到無法理解的段落，可以暫時把書闔上。書裡的問題不會因此消失，但至少會被封面擋住。至於明天要不要繼續，那是明天的攻擊者模型。

  謹將此書獻給所有曾經打開冰箱，忘記要拿什麼，卻仍然認真檢查每一層的人。我們對知識的追求，大致也是這個樣子。

  == 符號

  #table(
    columns: (auto, 1fr),
    stroke: none,
    inset: (x: 6pt, y: 4pt),
    table.hline(stroke: 0.6pt + rule),
    [$n$], [安全參數],
    [$x sample S$], [從有限集合 $S$ 中均勻取出 $x$],
    [$x <- cal(A)(y)$], [執行 (可能帶有隨機性的) 演算法 $cal(A)$，輸出記為 $x$],
    [$x || y$], [字串串接],
    [$x xor y$], [等長字串的逐位元互斥或],
    [${0,1}^ell$], [長度為 $ell$ 的位元字串集合],
    [PPT], [機率多項式時間 (probabilistic polynomial time)],
    [$negl(n)$], [可忽略函數],
    [$Adv$], [攻擊者的優勢，各章定義時說明是相對於 $1/2$ 還是兩個世界之差],
    table.hline(stroke: 0.6pt + rule),
  )

  = 登場人物

  #let portrait(file) = box(width: 28mm, height: 28mm, radius: 14mm, clip: true, stroke: 1.2pt + gold,
    place(dx: -6mm, dy: -1.5mm, image("assets/portraits/" + file, width: 40mm)))
  #let member(file, name, roman, role, body) = block(above: 0pt, below: 7mm, breakable: false, grid(
    columns: (28mm, 1fr), column-gutter: 7mm,
    portrait(file),
    [
      #text(size: 13pt, weight: 700, fill: navy, name)#h(0.7em)#text(size: 8pt, fill: muted, tracking: 0.5pt, roman) \
      #v(-2pt)#text(size: 9pt, weight: 500, fill: gold, role)
      #v(1pt)
      #set text(size: 9.5pt)
      #set par(leading: 0.85em)
      #body
    ],
  ))

  #text(size: 9.5pt, fill: muted)[各章章首故事的舞台是艾爾德蘭王國的王立魔法學園。王國以魔法為日常技術，社會仍維持王權與貴族階級。]
  #v(5mm)

  #member("liselotte.jpg", [莉澤洛特·馮·阿什克羅夫特], [Liselotte von Ashcroft], [阿什克羅夫特侯爵家千金，騎士科二年級])[劍術出眾，性格直率，行動往往先於思考。外表冷峻，在學園流言中被稱為「惡役千金」。]
  #member("edwina.jpg", [艾德溫娜·克雷斯], [Edwina Crace], [克雷斯公爵家千金，二年級，宮廷魔導師])[以學生身分兼任宮廷魔導師，是王國最年輕的一位。課餘多半待在學園的禁書庫。莉澤洛特的摯友。]
  #member("noah.jpg", [諾亞·艾佛雷特], [Noah Everett], [艾佛雷特伯爵家次女，騎士科二年級])[莉澤洛特的友人，兩人時常通信。性情溫和。]
  #member("caspar.jpg", [卡斯帕·瓦倫], [Caspar Wallen], [瓦倫侯爵家三男，學園情報社社長])[熱衷蒐集貴族之間的消息，對他人往來的書信尤其執著。]
  #member("seraphina.jpg", [瑟拉菲娜·露米耶], [Seraphina Lumière], [露米耶皇國第三皇女])[與莉澤洛特透過國境揭示板通信，兩人未曾謀面。性格直率。]

  #outline(title: [目錄], depth: 2)
]

#include "chapters/01-introduction.typ"
#include "chapters/02-perfect-secrecy.typ"
#include "chapters/03-computational-security.typ"
#include "chapters/04-prg-eav.typ"
#include "chapters/05-prf-modes.typ"
#include "chapters/06-padding-oracle-mac.typ"
#include "chapters/07-mac-constructions.typ"
#include "chapters/08-hash.typ"
#include "chapters/09-hash-applications.typ"
#include "chapters/10-random-oracle-dh.typ"
#include "chapters/11-public-key-encryption.typ"
#include "chapters/12-signatures.typ"

// 附錄：習題解答依章收錄。解答中的展示式不編號，避免與正文的式號重複
#[
  #set math.equation(numbering: none)
  #heading(numbering: none)[附錄：習題解答]

  #include "solutions/01-introduction.typ"
  #include "solutions/02-perfect-secrecy.typ"
  #include "solutions/03-computational-security.typ"
  #include "solutions/04-prg-eav.typ"
  #include "solutions/05-prf-modes.typ"
  #include "solutions/06-padding-oracle-mac.typ"
  #include "solutions/07-mac-constructions.typ"
  #include "solutions/08-hash.typ"
  #include "solutions/09-hash-applications.typ"
  #include "solutions/10-random-oracle-dh.typ"
  #include "solutions/11-public-key-encryption.typ"
  #include "solutions/12-signatures.typ"
]
