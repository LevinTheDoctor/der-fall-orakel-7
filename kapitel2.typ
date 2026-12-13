// =====================================================================
//  DER FALL ORAKEL-7 · KAPITEL ZWEI: Die Kacheln von Austin
//  Kurzes Nachtraining zu den typischen Stolperfallen.
//  Bauen:  python3 werkzeuge/formularfelder.py
// =====================================================================

#import "stil.typ": *
#let K2 = json("werkzeuge/aufgaben.json").kapitel2
#set document(title: "Der Fall ORAKEL-7 · Kapitel Zwei", author: "Detektei Null & Nichtig")
#show: vorlage

// ------------------------------------------------------------ Titel
#page(footer: none, {
  set align(center)
  v(1.2cm)
  kapitaelchen("Der Fall ORAKEL-7 · Fortsetzung", groesse: 9pt, abstand: 4pt)
  v(0.4cm)
  zierlinie(breite: 80%)
  text(font: "Didot", size: 40pt, weight: "bold")[Kapitel Zwei]
  v(-0.6cm)
  text(font: "Futura", size: 24pt, weight: "bold", fill: bordeaux, tracking: 3pt)[DIE KACHELN VON AUSTIN]
  v(-0.1cm)
  zierlinie(breite: 80%)
  v(0.6cm)
  box(inset: 4pt, sprite("wang", px: 6pt)) + h(0.6cm) + box(inset: 4pt, sprite("ada", px: 6pt)) + h(0.6cm) + box(inset: 4pt, sprite("orakel", px: 5pt))
  v(0.6cm)
  set par(justify: true)
  block(width: 85%, align(left)[
    Moschus sitzt hinter Gittern, ORAKEL-7 rattert wieder, und die Presse feiert. Nur Ada Lochstreifen ist nicht zufrieden. „Eine Walze allein macht keine Denkmaschine“, sagt sie und legt dir eine dünne Akte hin. „GROLL-1 brauchte noch etwas anderes. Und irgendwer hat es geliefert.“

    Dieses kurze Kapitel trainiert genau die Stellen, an denen Ermittler im ersten Fall am häufigsten danebenlagen: *das Ablesen von Result Sets*, *was COUNT bei NULL wirklich zählt* und *GROUP BY nach einem LEFT JOIN*. Sieben Aufgaben, ein Lösungswort mit sieben Buchstaben.
  ])
  v(1fr)
  grid(columns: (1fr, 1fr, 1fr), column-gutter: 10pt,
    kasten(titel: "Teil A")[Result Sets lesen \ 3 Aufgaben],
    kasten(titel: "Teil B")[COUNT und NULL \ 1 Aufgabe],
    kasten(titel: "Teil C")[GROUP BY mit LEFT JOIN \ 3 Aufgaben])
  v(0.6cm)
  kapitaelchen("Gleiche Datenbank · gleicher Container · Port 3307", groesse: 7.5pt, farbe: tinte)
  v(0.4cm)
})

// ------------------------------------------------------------ Teile
#let teil-figur = ("A": "ada", "B": "turingsfeld", "C": "ecke")

#for st in K2.stationen [
  #heading(level: 1)[Teil #st.nr · #st.titel]
  #align(center, kapitaelchen(st.thema, groesse: 9pt, farbe: petrol))
  #v(0.2cm)
  #grid(columns: (1fr, auto), column-gutter: 12pt, align: horizon,
    st.intro,
    box(stroke: 0.6pt + gold, inset: 4pt, fill: rgb("#e9dcbc").transparentize(30%), sprite(teil-figur.at(st.nr), px: 3.4pt)))
  #v(0.2cm)
  #kasten(titel: "Hausregeln der Detektei · Best Practice")[
    #for p in st.praxis [- #p]
  ]
  #for a in st.aufgaben { aufgabe(a, praefix: "k2_", zielname: "Lösungsfeld", zieltext: "des Lösungsworts") }
]

// ------------------------------------------------------------ Lösungswort
= Das Lösungswort

Trage jeden Buchstaben in das Feld mit seiner Nummer ein. In Acrobat Reader, Chrome, Edge oder Foxit geschieht das automatisch.

#v(0.5cm)
#align(center, {
  for i in range(K2.loesungswort.len()) {
    box(inset: 3pt, {
      align(center, text(font: "Futura", size: 7pt, fill: bordeaux)[#(i + 1)])
      v(-6pt)
      buchstabenfeld("k2_loesung_" + str(i + 1), groesse: 1.4cm)
    })
  }
})
#v(0.6cm)

#kasten(titel: "Die Frage der Inspektorin")[
  Was hat GROLL-1 außer der Goldenen Rechenwalze noch gebraucht, und wer hat es geliefert? Ein Hinweis steckt in Aufgabe Z.1: Sieh dir die erste Zahlung von Moschus genauer an, vor allem den Empfänger.
  #v(0.2cm)
  #box(width: 100%, height: 0.75cm, stroke: (bottom: 0.8pt + tinte), place(formfeld("k2_antwort", TW - 18pt, 0.75cm, groesse: 11)))
]

// ------------------------------------------------------------ Lösungen
= Versiegelte Akte zu Kapitel Zwei

#let ergebnis(a) = {
  set text(size: 7.4pt)
  table(columns: a.kopf.len(), stroke: 0.4pt + gold, inset: 3pt,
    fill: (_, y) => if y == 0 { tinte } else if calc.odd(y) { rgb("#f3e9cf").transparentize(30%) } else { none },
    ..a.kopf.map(k => text(fill: papier, font: "Courier New", weight: "bold", k)),
    ..a.zeilen.flatten().map(v => text(font: "Courier New", v)))
}

#for st in K2.stationen {
  for a in st.aufgaben {
    block(breakable: false, width: 100%, {
      grid(columns: (1fr, auto), align: horizon,
        text(font: "Futura", size: 8.5pt, weight: "medium", tracking: 1pt)[AUFGABE #a.id],
        box(fill: bordeaux, inset: (x: 6pt, y: 2pt), text(font: "Futura", size: 8pt, fill: papier)[FELD #a.feld → #a.buchstabe]))
      v(-4pt)
      raw(a.sql, lang: "sql", block: true)
      v(-2pt)
      ergebnis(a)
      text(size: 8pt, style: "italic")[Regel: #a.regeltext Wert: „#a.wert“ → *#a.buchstabe*]
      v(4pt)
    })
  }
}

#v(0.4cm)
#kasten(titel: "Auflösung", farbe: bordeaux)[
  Das Lösungswort ist *#K2.loesungswort*. Moschus hat am 13. Oktober 2,5 Millionen Mark an Jensen Wang (EmpfaengerID 5) überwiesen, Zweck: „Rechenkacheln (dringend)“. Wang hat geliefert, gegen Vorkasse, wie sein Telegramm um 21:01 Uhr verlangte. Strafbar ist das nicht: Er verkauft eben an alle. „Besonders an Diebe“, wie er zu Protokoll gab. Ada notiert es trotzdem. Man weiß ja nie, wer im nächsten Kapitel die Lederjacke trägt.
]
