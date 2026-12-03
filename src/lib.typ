// 本書共用樣式：版面、章節編號、定理類方框、演算法框、安全遊戲框、習題與解答。

#let ink = rgb("#172033")
#let muted = rgb("#667085")
#let navy = rgb("#243B64")
#let blue = rgb("#3568A8")
#let gold = rgb("#B98524")
#let green = rgb("#39745A")
#let paper = rgb("#FBFAF7")
#let rule = rgb("#D6DAE3")
#let panel = rgb("#F7F9FC")

#let sans-font = ("ZevHeiTC-N",)

// 定理類方框、習題、解答與方程式都以章為單位編號 (如 定義 3.2、習題 5.4、式 (2.7))
#let statement-counter = counter("crypto-statement")
#let exercise-counter = counter("crypto-exercise")
#let solution-counter = counter("crypto-solution")

#let chapter-number() = counter(heading).get().first()
#let in-chapter(c) = context [#chapter-number().#c.display("1")]

#let book(
  title: none,
  subtitle: none,
  author: none,
  body,
) = {
  set document(title: title, author: if author == none { () } else { (author,) })

  set page(
    paper: "a4",
    margin: (top: 26mm, bottom: 24mm, x: 27mm),
    fill: paper,
    header: context {
      let here-page = here().page()
      let starts = query(heading.where(level: 1)).filter(h => h.location().page() == here-page)
      if here-page > 1 and starts.len() == 0 {
        let prev = query(heading.where(level: 1).before(here()))
        if prev.len() > 0 {
          let ch = prev.last()
          set text(size: 8.5pt, fill: muted)
          grid(
            columns: (1fr, auto),
            gutter: 8pt,
            title,
            if ch.numbering != none [第 #counter(heading).at(ch.location()).first() 章 #h(4pt) #ch.body] else { ch.body },
          )
          v(-2pt)
          line(length: 100%, stroke: 0.45pt + rule)
        }
      }
    },
    footer: context {
      set text(size: 8.5pt, fill: muted)
      align(center, counter(page).display("1"))
    },
  )

  // 宙黑 wght 350 (Normal) 是為內文設計的字重，粗體用 600 拉開層級，不用 700 以免中文糊成一團
  set text(font: sans-font, size: 10.5pt, weight: 350, fill: ink, lang: "zh", region: "TW")
  set strong(delta: 250)
  // 數學式用 Typst 內建的 New Computer Modern Math，式中的中文退回宙黑
  show math.equation: set text(font: ("New Computer Modern Math", ..sans-font), weight: "regular")
  // 中文行距約為字高的 1.75 倍
  set par(justify: true, leading: 1em, spacing: 1.2em)
  set list(indent: 0.6em, body-indent: 0.6em, spacing: 0.75em, marker: text(fill: gold)[•])
  set enum(indent: 0.4em, body-indent: 0.6em, spacing: 0.75em)
  set quote(block: true)
  set table(stroke: 0.5pt + rule, inset: (x: 7pt, y: 5pt))
  set heading(numbering: "1.1")
  set math.equation(
    numbering: n => context numbering("(1.1)", chapter-number(), n),
    supplement: [式],
  )

  show link: set text(fill: blue)
  show emph: set text(fill: navy, weight: 500, style: "normal")
  show raw: set text(font: ("DejaVu Sans Mono", ..sans-font), size: 0.88em)
  show strong: set text(fill: navy)

  show heading: set text(font: sans-font, fill: navy)
  show heading: set par(justify: false)
  // 章首：極細的大號章碼配粗體章名，用滿字重軸的兩端做對比
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    if it.numbering != none {
      statement-counter.update(0)
      exercise-counter.update(0)
      solution-counter.update(0)
      counter(math.equation).update(0)
    }
    let edges = (top-edge: "cap-height", bottom-edge: "baseline")
    block(above: 0pt, below: 2.2em, width: 100%, stack(
      v(8mm),
      ..if it.numbering != none {
        (
          text(size: 10pt, weight: 500, fill: gold, tracking: 3pt, ..edges)[CHAPTER],
          v(12pt),
          text(size: 72pt, weight: 200, fill: gold, ..edges, counter(heading).display("1")),
          v(28pt),
        )
      },
      block(text(size: 24pt, weight: 700, it.body)),
      v(14pt),
      line(length: 100%, stroke: 0.5pt + gold),
    ))
  }
  show heading.where(level: 2): it => block(above: 2em, below: 1em, sticky: true)[
    #set text(size: 15pt)
    #if it.numbering != none {
      text(weight: 300, fill: gold, counter(heading).display("1.1"))
      h(0.7em)
    }
    #text(weight: 650, it.body)
  ]
  show heading.where(level: 3): it => block(above: 1.6em, below: 0.8em, sticky: true)[
    #set text(size: 12pt)
    #if it.numbering != none {
      text(weight: 350, fill: gold, counter(heading).display("1.1.1"))
      h(0.6em)
    }
    #text(weight: 600, it.body)
  ]
  show heading.where(level: 4): it => block(above: 1.2em, below: 0.6em, sticky: true)[
    #set text(size: 10.5pt, weight: 600, fill: blue)
    #it.body
  ]

  show outline.entry.where(level: 1): it => {
    v(1em, weak: true)
    text(weight: 600, fill: navy, it)
  }
  set outline.entry(fill: text(fill: rule, repeat(gap: 4pt)[·]))

  body
}

// 封面
#let title-page(title: none, subtitle: none, author: none, date: none) = page(
  header: none,
  footer: none,
  margin: (top: 23mm, bottom: 15mm, x: 22mm),
  background: image("assets/cover-shima-enaga.png", width: 100%, height: 100%, fit: "cover"),
)[
  #set text(font: sans-font, weight: 400)
  #set par(justify: false)
  #text(size: 13pt, weight: 500, fill: navy, tracking: 1.4pt)[MODERN CRYPTOGRAPHY]
  #v(8pt)
  #text(size: 44pt, weight: 900, fill: navy, title)
  #if subtitle != none {
    v(9pt)
    text(size: 14pt, fill: navy, subtitle)
  }
  #if author != none {
    v(18pt)
    text(size: 12pt, fill: ink, author)
  }
  #v(1fr)
  #if date != none {
    align(right, text(size: 10pt, fill: muted, date))
  }
]


// -- Statement boxes (definition / proposition / theorem / lemma / corollary) --

// 方框只留淡底色與左側細線，層級交給字重：標籤 650、標題 400、內文 350
#let box-label(kind, number, title, accent) = {
  text(weight: 650, fill: accent)[#kind #number]
  if title != none { text(weight: 400, fill: accent.darken(10%))[#h(0.5em)#title] }
}

// breakable: false 讓整個方框留在同一頁，章檔案可用 definition.with(breakable: false) 統一設定
#let statement(kind, title: none, accent: navy, breakable: true, body) = {
  statement-counter.step()
  block(
    breakable: breakable,
    width: 100%,
    inset: (left: 14pt, right: 12pt, top: 10pt, bottom: 11pt),
    fill: accent.lighten(94%),
    stroke: (left: 1.6pt + accent),
    above: 1.3em,
    below: 1.3em,
  )[
    #block(below: 0.75em, box-label(kind, in-chapter(statement-counter), title, accent))
    #body
  ]
}

#let definition(title: none, breakable: true, body) = statement("定義", title: title, accent: blue, breakable: breakable, body)
#let proposition(title: none, breakable: true, body) = statement("命題", title: title, accent: navy, breakable: breakable, body)
#let theorem(title: none, breakable: true, body) = statement("定理", title: title, accent: navy, breakable: breakable, body)
#let lemma(title: none, breakable: true, body) = statement("引理", title: title, accent: green, breakable: breakable, body)
#let corollary(title: none, breakable: true, body) = statement("推論", title: title, accent: navy, breakable: breakable, body)
#let example(title: none, breakable: true, body) = statement("例", title: title, accent: gold, breakable: breakable, body)


// -- Proof --------------------------------------------------------------

#let proof(title: none, breakable: true, body) = block(
  breakable: breakable,
  width: 100%,
  inset: (left: 14pt, right: 4pt, y: 2pt),
  stroke: (left: 0.6pt + muted.lighten(30%)),
  above: 1em,
  below: 1.3em,
)[
  #let tail = if title != none { h(0.4em) + text(weight: 400, fill: muted)[(#title)] }
  #text(weight: 650, fill: ink)[證明]#tail#h(0.8em)#body#h(1fr)#text(fill: muted, $square.stroked$)
]


// -- Remark ---------------------------------------------------------------

#let remark(label: "註", accent: gold, body) = block(
  breakable: true,
  width: 100%,
  inset: (left: 14pt, right: 10pt, y: 8pt),
  fill: accent.lighten(93%),
  stroke: (left: 1.6pt + accent.lighten(20%)),
  above: 1.1em,
  below: 1.2em,
)[
  #text(weight: 650, fill: accent.darken(10%))[#label]#h(0.8em)#body
]

// 直觀說明，以及證明前的策略概要
#let intuition = remark.with(label: "直觀", accent: blue)
#let roadmap = remark.with(label: "證明概要", accent: blue)


// -- Story ------------------------------------------------------------------

// 章首的引子故事。框上不放任何標籤文字，只靠底色、圓角、細邊與較寬的行距和正文區隔
#let story(body) = block(
  breakable: true,
  width: 100%,
  inset: (x: 18pt, top: 13pt, bottom: 14pt),
  radius: 10pt,
  fill: gold.lighten(93%),
  stroke: 0.5pt + gold.lighten(50%),
  above: 0.4em,
  below: 2em,
)[
  #set text(size: 9.5pt, fill: ink.lighten(12%))
  #set par(leading: 0.95em, spacing: 0.8em, justify: true, first-line-indent: (amount: 2em, all: true))
  #body
]


// -- Algorithm and security game -------------------------------------------

// 演算法與安全實驗共用的框：細框線，標頭是淡色帶，名稱用 650
#let framed(kind, name, accent, side: none, breakable: true, body) = block(
  breakable: breakable,
  width: 100%,
  stroke: 0.6pt + accent.lighten(45%),
  radius: 2pt,
  clip: true,
  above: 1.3em,
  below: 1.3em,
)[
  #block(
    width: 100%,
    inset: (x: 12pt, y: 7pt),
    fill: accent.lighten(88%),
    below: 0pt,
    grid(
      columns: (1fr, auto),
      align: horizon,
      [#text(size: 9pt, weight: 500, fill: accent, tracking: 1pt)[#kind]#h(0.8em)#text(weight: 650, fill: accent.darken(15%), name)],
      if side != none { text(size: 9pt, fill: accent)[#side] },
    ),
  )
  #block(width: 100%, inset: (x: 12pt, top: 10pt, bottom: 11pt), fill: accent.lighten(96%), body)
]

#let algorithm(name, inputs: none, outputs: none, breakable: true, body) = framed("演算法", name, navy, breakable: breakable)[
  #if inputs != none or outputs != none {
    block(below: 0.8em)[
      #set par(spacing: 0.4em)
      #if inputs != none [#text(weight: 600, fill: navy)[輸入]#h(0.6em)#inputs]
      #if inputs != none and outputs != none { parbreak() }
      #if outputs != none [#text(weight: 600, fill: navy)[輸出]#h(0.6em)#outputs]
    ]
  }
  #body
]

#let security-game(name, adversary: $cal(A)$, breakable: true, body) = framed(
  "安全實驗",
  name,
  green,
  side: [攻擊者 #adversary],
  breakable: breakable,
  body,
)

// -- Math operators shared by all chapters ---------------------------------

#let Gen = math.op("Gen")
#let Enc = math.op("Enc")
#let Dec = math.op("Dec")
#let PrivK = math.op("PrivK")
#let Adv = math.op("Adv")
#let negl = math.op("negl")
#let poly = math.op("poly")
#let Func = math.op("Func")
#let IV = math.op("IV")
#let sample = $arrow.r.long$


// -- Exercises and solutions -----------------------------------------------

// 習題與解答的小題一律編成 (a)(b)(c)
#let sub-enum(body) = {
  set enum(numbering: "(a)", indent: 0pt, body-indent: 0.6em)
  body
}

// 標題加 star: true 表示進階題，題號前加 *
#let exercise(title: none, star: false, body) = {
  exercise-counter.step()
  block(
    breakable: false,
    width: 100%,
    inset: (left: 14pt, right: 12pt, top: 10pt, bottom: 11pt),
    fill: panel,
    stroke: (left: 1.6pt + gold),
    above: 1.1em,
    below: 1.1em,
  )[
    #block(below: 0.75em, box-label([#if star [\*]習題], in-chapter(exercise-counter), title, navy))
    #sub-enum(body)
  ]
}

// 附錄依章收錄解答：solutions-of 設定目前的章號並重設解答計數
#let solution-chapter = state("solution-chapter", 0)
#let solutions-of(n, title) = {
  solution-chapter.update(n)
  solution-counter.update(0)
  heading(level: 2, numbering: none)[第 #n 章#h(0.6em)#title]
}

// 解答依序對應該章的習題，編號自動與習題相同
#let solution(body) = {
  solution-counter.step()
  block(
    breakable: true,
    width: 100%,
    inset: (left: 14pt, right: 10pt, y: 4pt),
    stroke: (left: 1.6pt + green.lighten(30%)),
    above: 1.2em,
    below: 1.4em,
  )[
    #block(below: 0.75em, text(weight: 650, fill: green.darken(10%))[習題 #context [#solution-chapter.get().#solution-counter.display("1")] 解答])
    #sub-enum(body)
  ]
}
