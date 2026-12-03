// fletcher 圖示的共用元件。章檔案用 #import "../figs.typ": * 載入，同時帶入 diagram、edge、node。
#import "@preview/fletcher:0.5.8": diagram, edge, node
#import "lib.typ": blue, gold, ink, navy

// 方塊圖用的方框與 XOR 節點
#let fbox(pos, body, name) = node(
  pos,
  body,
  name: name,
  shape: rect,
  stroke: 0.6pt + navy,
  fill: white,
  inset: 5pt,
  corner-radius: 2pt,
)
#let xnode(pos, name) = node(pos, $⊕$, name: name, inset: 1pt)

// 化約圖：左邊是外層挑戰者或 oracle，虛線框是化約，框內右邊是被呼叫的攻擊者。
// 每一列是一種互動，四個欄位依序為
//   aq：攻擊者交給化約的查詢   bq：化約交給外層的查詢
//   ca：外層回給化約的答案     ba：化約回給攻擊者的答案
// note 是化約在這一列做的處理，欄位為 none 時不畫該箭頭。output 是化約最後的輸出。
#let redfig(outer, mid, inner, rows, output: none) = {
  let R = rows.len()
  let names(p) = range(R).map(i => label(p + str(i)))
  let (cs, as_, ns) = (names("rf-c"), names("rf-a"), names("rf-n"))
  let seg(x, y, nm) = node((x, y), [], name: nm, width: 28mm, height: 13mm, stroke: none)
  let arrow(a, b, lab) = edge(a, b, "-|>", shift: -4pt, label: lab, label-side: right, label-sep: 2pt)
  let title(body, fill: ink) = {
    set par(justify: false)
    align(center, text(weight: 700, fill: fill, body))
  }
  // 左右兩欄的實線方框，由標題與每列的隱形段落圍成，箭頭才會停在方框邊上
  let column(head, segs, fill) = node(enclose: (head, ..segs), stroke: 0.8pt + navy, fill: fill, inset: 0pt, snap: false, layer: -1)
  set text(size: 9pt)
  align(center, diagram(
    spacing: (22mm, 3mm),
    node((0, 0), title(outer), name: <rf-ct>, width: 28mm, height: 14mm, stroke: none),
    node((2, 0), title(inner), name: <rf-at>, width: 28mm, height: 14mm, stroke: none),
    node((1, 0), title(mid, fill: blue), name: <rf-rt>, stroke: none),
    ..cs.enumerate().map(((i, c)) => seg(0, i + 1, c)),
    ..as_.enumerate().map(((i, a)) => seg(2, i + 1, a)),
    ..rows
      .enumerate()
      .map(((i, (aq, bq, ca, ba, note))) => {
        let (c, a, n) = (cs.at(i), as_.at(i), ns.at(i))
        let arrows = ((aq, a, n), (ba, n, a), (bq, n, c), (ca, c, n))
          .filter(((lab, ..)) => lab != none)
          .map(((lab, s, t)) => arrow(s, t, lab))
        (node((1, i + 1), note, name: n, width: 40mm, inset: 4pt, fill: gold.lighten(88%), stroke: 0.5pt + gold),) + arrows
      })
      .flatten(),
    ..if output != none {
      (
        node((1, R + 1.6), output, name: <rf-out>, inset: 4pt),
        edge(ns.last(), <rf-out>, "-|>"),
      )
    },
    column(<rf-ct>, cs, navy.lighten(93%)),
    column(<rf-at>, as_, white),
    node(
      enclose: (<rf-rt>, <rf-at>, ..ns),
      stroke: (paint: blue, thickness: 0.8pt, dash: "dashed"),
      inset: 7pt,
      corner-radius: 4pt,
      snap: false,
      layer: -2,
    ),
  ))
}
