// Gemeinsamer Stil für Regelbuch und Kapitel Zwei
//  DER FALL ORAKEL-7 · Ein Regelbuch für Ermittler der strukturierten Abfrage
//  Kompilieren:  typst compile regelbuch.typ regelbuch_ohne_felder.pdf
//                python3 werkzeuge/formularfelder.py
// =====================================================================

#let SPR = json("werkzeuge/sprites.json")

// ------------------------------------------------------------ Farben
#let tinte = rgb("#2b2620")
#let gold = rgb("#a8842f")
#let goldhell = rgb("#c9a14a")
#let petrol = rgb("#2f4a4a")
#let bordeaux = rgb("#6b2d2d")
#let papier = rgb("#efe3c6")
#let papierdunkel = rgb("#d9c49a")

#let TW = 16cm   // Satzspiegelbreite

// ------------------------------------------------------------ Zufall
#let rnd(seed) = calc.rem(calc.abs(seed * 1103515245 + 12345), 2147483647) / 2147483647

// ------------------------------------------------------------ Pixel-Figuren
#let sprite(name, px: 3pt) = {
  let s = SPR.at(name)
  box(width: 16 * px, height: 20 * px, {
    for (y, row) in s.rows.enumerate() {
      for (x, ch) in row.clusters().enumerate() {
        if ch != "." {
          place(dx: x * px, dy: y * px,
            rect(width: px + 0.08pt, height: px + 0.08pt, fill: rgb(s.palette.at(ch)), stroke: none))
        }
      }
    }
  })
}

// ------------------------------------------------------------ Formularfelder
// Zeichnet nur einen Platzhalter und merkt sich die Position.
// werkzeuge/formularfelder.py macht daraus echte PDF-Eingabefelder.
#let formfeld(name, breite, hoehe, mehrzeilig: false, max: 0, groesse: 0, zentriert: false) = box(
  width: breite, height: hoehe,
  context {
    let p = here().position()
    [#metadata((name: name, seite: p.page, x: p.x.pt(), y: p.y.pt(), b: breite.pt(), h: hoehe.pt(),
      mehrzeilig: mehrzeilig, max: max, groesse: groesse, zentriert: zentriert)) <formfeld>]
  })

#let linienfeld(name, breite, hoehe, zeilen: 6) = box(width: breite, height: hoehe,
  stroke: 0.6pt + tinte, fill: rgb("#f6eed8").transparentize(20%), radius: 0pt, {
    for i in range(1, zeilen) {
      place(dy: hoehe * i / zeilen, line(length: breite, stroke: (paint: papierdunkel, thickness: 0.4pt, dash: "dotted")))
    }
    place(formfeld(name, breite, hoehe, mehrzeilig: true, groesse: 9))
  })

#let buchstabenfeld(name, groesse: 1.1cm) = box(width: groesse, height: groesse,
  stroke: 1.2pt + tinte, fill: rgb("#fbf5e4"), {
    place(dx: 2pt, dy: 2pt, rect(width: groesse - 4pt, height: groesse - 4pt, stroke: 0.4pt + gold))
    place(formfeld(name, groesse, groesse, max: 1, groesse: 20, zentriert: true))
  })

// ------------------------------------------------------------ Art-déco-Ornamente
#let faecher(r: 1.4cm, strahlen: 13, farbe: gold) = box(width: 2 * r, height: r, {
  for i in range(strahlen) {
    let w = 180deg * (i + 0.5) / strahlen
    place(dx: r, dy: r, line(angle: -w, length: r, stroke: 0.7pt + farbe))
  }
  place(dx: r - r * 0.35, dy: r - r * 0.35, circle(radius: r * 0.35, fill: papier, stroke: 1pt + farbe))
  place(dx: r - r * 0.18, dy: r - r * 0.18, circle(radius: r * 0.18, fill: farbe, stroke: none))
  place(dy: r - 0.5pt, line(length: 2 * r, stroke: 1pt + farbe))
})

#let raute(g: 5pt, farbe: gold) = box(width: g, height: g, baseline: 0pt,
  place(polygon(fill: farbe, (g / 2, 0pt), (g, g / 2), (g / 2, g), (0pt, g / 2))))

#let zierlinie(breite: 100%, farbe: gold) = {
  set align(center)
  box(width: breite, height: 8pt, {
    place(dy: 2pt, line(length: 100%, stroke: 0.5pt + farbe))
    place(dy: 5pt, line(length: 100%, stroke: 1.2pt + farbe))
    place(center + horizon, dy: 0pt, box(fill: papier, inset: (x: 4pt), raute(g: 8pt, farbe: farbe)))
  })
}

#let ecke-stufen(farbe) = {
  // Zikkurat-Ecke, dreifach gestuft
  for (i, l) in ((0, 1.6cm), (1, 1.1cm), (2, 0.6cm)) {
    let o = i * 4pt
    place(dx: o, dy: o, line(length: l, stroke: 0.8pt + farbe))
    place(dx: o, dy: o, line(angle: 90deg, length: l, stroke: 0.8pt + farbe))
  }
  place(dx: 14pt, dy: 14pt, raute(g: 6pt, farbe: farbe))
}

#let rahmen = context {
  let n = here().page()
  let w = page.width
  let h = page.height
  // Grund: gealtertes Papier
  place(rect(width: w, height: h, fill: gradient.radial(
    (rgb("#f4e9cf"), 0%), (rgb("#ecdcb8"), 55%), (rgb("#d6bd8c"), 100%), radius: 85%)))
  // Stockflecken
  for i in range(14) {
    let s = n * 97 + i * 13
    let x = rnd(s) * w
    let y = rnd(s + 5) * h
    let r = 1pt + rnd(s + 9) * 6pt
    place(dx: x, dy: y, circle(radius: r, fill: rgb("#8a6a3a").transparentize(88% - rnd(s + 2) * 8%), stroke: none))
  }
  // Kaffeering auf manchen Seiten
  if calc.rem(n, 5) == 2 {
    let x = (0.55 + rnd(n) * 0.3) * w
    let y = (0.62 + rnd(n + 1) * 0.25) * h
    place(dx: x, dy: y, circle(radius: 2.1cm, fill: none, stroke: 3pt + rgb("#7a5226").transparentize(88%)))
    place(dx: x + 4pt, dy: y + 2pt, circle(radius: 2.0cm, fill: none, stroke: 1.2pt + rgb("#7a5226").transparentize(85%)))
  }
  // Doppelrahmen
  let m = 0.9cm
  place(dx: m, dy: m, rect(width: w - 2 * m, height: h - 2 * m, stroke: 1.4pt + tinte.transparentize(15%)))
  place(dx: m + 4pt, dy: m + 4pt, rect(width: w - 2 * m - 8pt, height: h - 2 * m - 8pt, stroke: 0.5pt + gold))
  // Ecken
  let e = m + 8pt
  place(dx: e, dy: e, ecke-stufen(gold))
  place(dx: w - e, dy: e, scale(x: -100%, origin: top + left, ecke-stufen(gold)))
  place(dx: e, dy: h - e, scale(y: -100%, origin: top + left, ecke-stufen(gold)))
  place(dx: w - e, dy: h - e, scale(x: -100%, y: -100%, origin: top + left, ecke-stufen(gold)))
  // Fächer oben
  place(dx: w / 2 - 1cm, dy: m + 4pt, faecher(r: 1cm, strahlen: 11))
}

// ------------------------------------------------------------ Grundeinstellungen

#let kapitaelchen(t, groesse: 9pt, farbe: gold, abstand: 2.5pt) = text(font: "Futura", size: groesse,
  fill: farbe, tracking: abstand, weight: "medium", upper(t))


#let kasten(titel: none, farbe: petrol, body) = block(width: 100%, breakable: true,
  stroke: 0.8pt + farbe, inset: 0pt, fill: rgb("#f3e9cf").transparentize(25%), {
    if titel != none {
      block(width: 100%, fill: farbe, inset: (x: 8pt, y: 4pt), below: 0pt,
        text(font: "Futura", size: 8.5pt, fill: papier, tracking: 2pt, weight: "medium", upper(titel)))
    }
    block(inset: 9pt, above: 0pt, body)
  })

#let telegramm(von, an, body) = block(width: 100%, inset: 0pt, {
  block(width: 100%, fill: rgb("#e8d6a8"), stroke: 0.8pt + tinte, inset: 10pt, {
    kapitaelchen("Telegramm · Funkstation Neu-Palo", farbe: bordeaux, groesse: 8pt)
    linebreak()
    text(font: "Courier New", size: 8pt)[VON: #von #h(1em) AN: #an]
    line(length: 100%, stroke: 0.5pt + tinte)
    set par(justify: false)
    text(font: "American Typewriter", size: 9.5pt, upper(body))
  })
})

#let wertleiste(name, wert) = {
  grid(columns: (1.9cm, 1fr), align: horizon, column-gutter: 2pt,
    text(font: "Futura", size: 6.5pt, tracking: 1pt, upper(name)),
    box(for i in range(20) {
      box(width: 3.6pt, height: 3.6pt, baseline: 0pt, polygon(
        fill: if i < wert { bordeaux } else { none }, stroke: 0.35pt + tinte,
        (1.8pt, 0pt), (3.6pt, 1.8pt), (1.8pt, 3.6pt), (0pt, 1.8pt)))
      h(0.5pt)
    }))
}

#let charakterbogen(bild, name, rolle, werte, text-inhalt, zitat) = block(width: 100%, breakable: false,
  stroke: 0.8pt + tinte, inset: 0pt, fill: rgb("#f3e9cf").transparentize(30%), {
    grid(columns: (3.6cm, 1fr), fill: (x, _) => if x == 0 { petrol.transparentize(85%) } else { none },
      align(center + horizon, block(inset: 8pt,
        box(stroke: 0.6pt + gold, inset: 4pt, fill: rgb("#e9dcbc"), sprite(bild, px: 3.6pt)))),
      block(inset: 8pt, {
      text(font: "Didot", size: 14pt, weight: "bold", name)
      linebreak()
      kapitaelchen(rolle, groesse: 7pt)
      v(2pt)
      set text(size: 9pt)
      text-inhalt
      v(3pt)
      grid(columns: (1fr, 1fr), row-gutter: 3pt, column-gutter: 8pt,
        ..werte.map(((n, w)) => wertleiste(n, w)))
      v(3pt)
      text(style: "italic", size: 9pt, fill: bordeaux)[„#zitat“]
    }))
  })


// ------------------------------------------------------------ Vorlage
#let vorlage(body) = {
  set page(paper: "a4", margin: (x: 2.5cm, top: 2.6cm, bottom: 2.4cm), background: rahmen,
    footer: context {
      let n = counter(page).get().first()
      if n > 1 {
        set align(center)
        set text(font: "Futura", size: 8pt, fill: tinte, tracking: 2pt)
        box(baseline: 30%, raute(g: 5pt))
        h(6pt)
        [#n]
        h(6pt)
        box(baseline: 30%, raute(g: 5pt))
      }
    })
  set text(font: "Baskerville", size: 10.5pt, lang: "de", fill: tinte, hyphenate: true)
  set par(justify: true, leading: 0.62em, spacing: 0.9em)
  show raw: set text(font: "Courier New", size: 8.6pt)
  show raw.where(block: true): it => block(width: 100%, fill: rgb("#e9dcbc").transparentize(30%),
    inset: 7pt, stroke: (left: 2pt + gold), it)
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    v(0.6cm)
    set align(center)
    block(width: 100%, {
      set text(hyphenate: false)
      set par(justify: false)
      text(font: "Didot", size: 23pt, fill: tinte, it.body)
      v(-0.2cm)
      zierlinie(breite: 70%)
    })
    v(0.3cm)
  }
  show heading.where(level: 2): it => block(above: 1.2em, below: 0.7em, {
    text(font: "Futura", size: 11pt, fill: petrol, tracking: 1.8pt, weight: "medium", upper(it.body))
    v(-0.5em)
    line(length: 100%, stroke: 0.6pt + gold)
  })
  body
}

#let regel-tabelle(a) = {
  let (z, sp, art) = a.regel
  let zeile = if z == "anzahl" { [alle zählen] } else if z == -1 { [letzte Zeile] } else { [#(("erste", "zweite", "dritte").at(z)) Zeile] }
  let spalte = if z == "anzahl" { [Anzahl der Ergebniszeilen] } else { [#(sp + 1). Spalte (#a.kopf.at(sp))] }
  let wandel = if art == "zahl" { [Zahl → Buchstabe (1 = A)] } else { [erster Buchstabe des Werts] }
  let zelle(titel, inhalt) = box(stroke: 0.5pt + petrol, inset: (x: 5pt, y: 3pt), fill: rgb("#f6eed8"), {
    text(font: "Futura", size: 6pt, tracking: 1pt, fill: petrol, upper(titel))
    linebreak()
    text(size: 9pt, weight: "bold", inhalt)
  })
  zelle("Zeile", zeile)
  h(2pt); text(fill: gold)[▸]; h(2pt)
  zelle("Spalte", spalte)
  h(2pt); text(fill: gold)[▸]; h(2pt)
  zelle("Daraus", wandel)
}

#let aufgabe(a, praefix: "", zielname: "Rätselfeld", zieltext: "des Kreuzworträtsels") = block(width: 100%, breakable: false, above: 0.9em, below: 1.1em, {
  block(width: 100%, breakable: false, above: 0pt, below: 0.4em, {
    // Kopfleiste
    block(width: 100%, fill: tinte, inset: (x: 8pt, y: 4pt), below: 0pt, grid(columns: (1fr, auto),
      text(font: "Futura", size: 9pt, fill: papier, tracking: 2pt, weight: "medium")[AUFGABE #a.id],
      text(font: "Futura", size: 8pt, fill: goldhell, tracking: 1.5pt)[BUCHSTABE FÜR #upper(zielname) #a.feld]))
    block(width: 100%, stroke: (x: 0.8pt + tinte, bottom: 0.8pt + tinte), inset: 9pt, above: 0pt, {
      text(style: "italic", fill: bordeaux.darken(10%), a.story)
      v(2pt)
      text(weight: "bold", a.frage)
      v(4pt)
      text(font: "Futura", size: 7.5pt, tracking: 1pt, fill: petrol)[DEINE ABFRAGE]
      v(-4pt)
      linienfeld(praefix + "abfrage_" + a.id.replace(".", "_"), TW - 18pt - 1.6pt, 3.3cm, zeilen: 7)
      v(4pt)
      grid(columns: (1fr, auto), column-gutter: 10pt, align: horizon,
        {
          text(font: "Futura", size: 7.5pt, tracking: 1pt, fill: petrol)[BUCHSTABENREGEL]
          v(-2pt)
          regel-tabelle(a)
          v(-2pt)
          text(size: 8pt, fill: tinte.lighten(25%))[Dein Buchstabe gehört in Feld #a.feld #zieltext.]
        },
        buchstabenfeld(praefix + "buchstabe_" + a.id.replace(".", "_")))
    })
  })
  block(width: 100%, breakable: false, above: 0.3em, below: 0pt, inset: (left: 10pt, rest: 6pt),
    stroke: (left: 3pt + gold), fill: rgb("#efe0bb").transparentize(30%), {
      text(font: "Futura", size: 7.5pt, tracking: 1.5pt, fill: gold.darken(20%))[WAS DU GELERNT HAST]
      linebreak()
      text(size: 9.5pt, a.gelernt)
    })
})

