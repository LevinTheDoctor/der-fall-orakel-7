// =====================================================================
//  DER FALL ORAKEL-7 · Ein Regelbuch für Ermittler der strukturierten Abfrage
//  Bauen:  python3 werkzeuge/formularfelder.py
// =====================================================================

#import "stil.typ": *
#let DATEN = json("werkzeuge/aufgaben.json")
#let NPCS = json("werkzeuge/npcs.json")
#set document(title: "Der Fall ORAKEL-7", author: "Detektei Null & Nichtig")
#show: vorlage

// =====================================================================
//  TITELSEITE
// =====================================================================
#page(footer: none, {
  set align(center)
  v(0.9cm)
  kapitaelchen("Detektei Null & Nichtig präsentiert", groesse: 9pt, abstand: 4pt)
  v(0.5cm)
  text(font: "Didot", size: 15pt, style: "italic")[Ein Regelbuch für Ermittler der strukturierten Abfrage]
  v(0.4cm)
  zierlinie(breite: 80%)
  v(0.2cm)
  text(font: "Didot", size: 50pt, weight: "bold", tracking: 1pt)[DER FALL]
  v(-0.9cm)
  text(font: "Futura", size: 62pt, weight: "bold", fill: bordeaux, tracking: 6pt)[ORAKEL-7]
  v(-0.3cm)
  zierlinie(breite: 80%)
  v(0.5cm)
  box(stroke: 1pt + gold, inset: 10pt, fill: rgb("#e9dcbc").transparentize(20%), sprite("orakel", px: 4.6pt))
  v(0.2cm)
  {
    let kast = ("moschus", "altmann", "amadeo", "pferd", "wang", "zuckerbaecker", "ada")
    for k in kast { box(inset: 3pt, sprite(k, px: 2.6pt)) }
  }
  v(0.6cm)
  text(size: 10.5pt)[Ein Kriminalspiel in neun Stationen über Joins, Gruppen, Unterabfragen \ und die Frage, wer die Goldene Rechenwalze gestohlen hat.]
  v(0.4cm)
  grid(columns: (1fr, 1fr, 1fr), column-gutter: 10pt,
    kasten(titel: "Spieler")[1 Ermittler \ (du)],
    kasten(titel: "Spieldauer")[ein Abend \ oder eine Klausur],
    kasten(titel: "Benötigt")[MariaDB, Docker, \ starker Kaffee])
  v(1fr)
  kapitaelchen("Neu-Palo · Anno 1926 · MariaDB-Dialekt · Dritte Normalform", groesse: 7.5pt, farbe: tinte)
  v(0.4cm)
})

// =====================================================================
#outline(title: [Inhalt], depth: 1, indent: 0pt)

// =====================================================================
= Prolog: Die Nacht der Denkmaschinen

#text(font: "Didot", size: 13pt, style: "italic")[Neu-Palo, Kalifornien, 13. Oktober 1926.]

Die Welt ist verrückt nach Denkmaschinen. Jeder Salon hat eine, jeder Bankier will eine, und jeder Industrielle behauptet, seine sei kurz davor, *die Allgemeine Gedankenmaschine* zu werden: bis Weihnachten. Spätestens Ostern. Ganz sicher aber 1930.

An diesem Abend hebt die *LZ 127 Hindenbug* in Neu-Palo ab, Ziel Austin. An Bord präsentiert die *Offenes Orakel AG* ihr Meisterwerk *ORAKEL-7*: 175 000 Zahnräder, eine Goldene Rechenwalze und das Versprechen, auf jede Frage eine Antwort zu haben. Wie die Maschine funktioniert, verrät die Offenes Orakel AG übrigens niemandem. Der Name sei „eher ein Gefühl“.

Die feine Gesellschaft ist vollzählig: der Raketenbaron *Elon Moschus*, der das Orakel einst mitgründete und es im Zorn verließ; *Samuel Altmann*, der es heute leitet und dabei sehr ruhig in seinem Rollkragen sitzt; der Bedenkenträger *Dario Amadeo* mit seinem Sicherheitspferd *Klaudius*; *Jensen Wang*, der allen Rechenkacheln verkauft; und ein halber Zeppelin voller Kellner, Maschinisten, Börsenmakler und Prompt-Flüsterer, deren Namen niemand behält.

Um 22:20 Uhr betritt Altmann den Maschinensaal. ORAKEL-7 rattert ein letztes „Wie kann ich Ihnen heute helfen?“ und verstummt. Der Walzenschacht ist leer. *Die Goldene Rechenwalze ist fort.*

#v(0.3cm)
#telegramm("INSPEKTORIN A. LOCHSTREIFEN", "DETEKTEI NULL & NICHTIG")[
Walze gestohlen stop an Bord Hindenbug stop alle verdächtig stop besonders die reichen stop bordverwaltung hat alles in einer relationalen kartei erfasst stop dritte normalform stop kapitän besteht darauf stop schicken sie ihre beste kraft stop oder die einzige die SQL kann stop
]
#v(0.3cm)

Die beste Kraft ist im Urlaub. Die einzige, die SQL kann, bist du: Junior-Ermittler der Detektei *Null & Nichtig*, frisch von der Abendschule für strukturierte Abfragesprache. Kapitän Ecke drückt dir den Schlüssel zum Kartenarchiv in die Hand: eine MariaDB mit dreizehn Tabellen, sauber normalisiert, „denn ein Luftschiff in dritter Normalform stürzt nicht ab“.

#align(center, box(inset: 6pt, sprite("spieler", px: 4pt)) + box(inset: 6pt, sprite("ada", px: 4pt)) + box(inset: 6pt, sprite("ecke", px: 4pt)))

// =====================================================================
= Spielregeln

== So funktioniert der Fall

+ *Starte das Archiv.* Die Datenbank läuft in einem Docker-Container (Anleitung im Anhang „Einrichtung mit Docker“). Melde dich an und wähle die Datenbank `detektei`.
+ *Arbeite die Stationen ab.* Jede Station behandelt ein Thema aus dem SQL-Syntaxblatt: erst ein kurzer Lehrtext, dann die *Hausregeln der Detektei* (Best Practices), dann drei bis vier Aufgaben.
+ *Schreibe die Abfrage.* In das Feld „Deine Abfrage“ kannst du direkt im PDF tippen. Führe sie in MariaDB aus.
+ *Lies den Buchstaben ab.* Jede Aufgabe nennt eine *Buchstabenregel* in drei Schritten: welche *Zeile*, welche *Spalte* (gezählt in der Reihenfolge, die die Aufgabe für die Ausgabe nennt) und wie daraus ein Buchstabe wird. Bei Zahlen gilt der Zahlenschlüssel unten: 1 = A, 2 = B, … 26 = Z. Achtung: Die gesuchte Spalte ist oft *nicht* die erste. Bei „Anzahl der Ergebniszeilen“ zählst du einfach, wie viele Zeilen herauskommen.
+ *Der Buchstabe wandert von selbst.* In Acrobat Reader, Foxit, Chrome oder Edge wird jeder eingetragene Buchstabe automatisch in sein Kreuzworträtsel-Feld übernommen. (Die Vorschau-App von macOS kann das nicht, dort trägst du ihn von Hand ein.)
+ *Trage ihn ins Kreuzworträtsel ein.* Jede Aufgabe gehört zu genau einem nummerierten Feld des Rätsels am Ende. Die Felder sind absichtlich durcheinander. Füllst du alle 31 Felder richtig, nennt das Rätsel Täter, Kronzeugen, Tatort, Beweisstück und Motiv.
+ *Lies, was du gelernt hast.* Nach jeder Aufgabe steht eine Erkenntnis. Sie verrät nicht die Lösung, sondern das Prinzip dahinter.

Wer feststeckt, findet im Anhang „Versiegelte Akte“ alle Lösungen samt erwartetem Ergebnis. Ein Ehrenwort unter Ermittlern: erst nach drei ehrlichen Versuchen öffnen.

== Der Zahlenschlüssel

#{
  set text(font: "Futura", size: 8pt)
  let zellen = ()
  for i in range(26) {
    zellen.push(box(width: 100%, inset: 2pt, align(center)[#text(size: 11pt, weight: "bold", fill: bordeaux, str.from-unicode(65 + i)) \ #(i + 1)]))
  }
  table(columns: 13, stroke: 0.5pt + gold, fill: rgb("#f3e9cf").transparentize(30%), ..zellen)
}

== Die Stationen im Überblick

#table(columns: (auto, 1fr, 1fr), stroke: 0.5pt + gold, inset: 5pt,
  fill: (_, y) => if y == 0 { petrol } else { none },
  text(fill: papier, font: "Futura", size: 8pt)[STATION], text(fill: papier, font: "Futura", size: 8pt)[TITEL], text(fill: papier, font: "Futura", size: 8pt)[THEMA],
  ..DATEN.stationen.map(s => (s.nr, s.titel, s.thema)).flatten(),
  [Epilog], [Die Akte wird geschlossen], [INSERT, UPDATE, Transaktion, View, Rechte])

== Ein Wort zur Normalisierung

Die Bordkartei ist in *dritter Normalform* (3NF) angelegt. Das ist der Grund, warum du so oft joinen musst, und zugleich der Grund, warum die Daten nicht lügen:

- *1. Normalform:* Jede Zelle enthält genau einen Wert. Deshalb gibt es die Tabelle `passage` statt einer Spalte „Fahrgäste: Moschus, Altmann, …“ in `fahrt`.
- *2. Normalform:* Jedes Nicht-Schlüssel-Attribut hängt vom *ganzen* Primärschlüssel ab. In `passage` ist der Schlüssel (FahrtID, PersonID); die Kabine hängt von beidem ab, denn dieselbe Person schläft auf jeder Fahrt woanders.
- *3. Normalform:* Kein Nicht-Schlüssel-Attribut hängt transitiv von einem anderen ab. Der Stadtname steht nicht in `firma`, sondern über `StadtID` in `stadt`; der Berufsname nicht in `person`, sondern in `beruf`.

// =====================================================================
= Dramatis Personae

#text(style: "italic")[Die Werte folgen dem bewährten Zwanzig-Punkte-System der Detektei. Sie sind vollkommen objektiv und wurden von einem Pferd gegengelesen.]

#v(0.2cm)
#let bogen = (
  ("moschus", "Elon Moschus", "Der Raketenbaron · Moschus Raketen & Telegraphen",
   (("Hype", 20), ("Kapital", 20), ("Bedenken", 1), ("Ehrlichkeit", 4)),
   [Gründete einst die Offenes Orakel AG und verließ sie, als man ihn nicht zum Kaiser machen wollte. Kündigt seit 1919 die selbstfahrende Droschke für „nächstes Jahr“ an. Hat neuerdings eigene Groll-Werke in Austin.],
   [Die Walze? Nie gesehen. Aber meine ist sowieso größer.]),
  ("altmann", "Samuel Altmann", "Sam · Leitung der Offenes Orakel AG",
   (("Hype", 18), ("Kapital", 17), ("Bedenken", 9), ("Ehrlichkeit", 8)),
   [Spricht leise, trägt Rollkragen und sammelt Kapital wie andere Leute Briefmarken. Besitzt nach eigener Aussage „keinerlei Anteile“, weshalb sein Vermögen in der Kartei als NULL geführt wird.],
   [Wir sind sehr nah dran. Ich darf nur nicht sagen, woran.]),
  ("amadeo", "Dario Amadeo", "Der Bedenkenträger · Anthropos & Söhne",
   (("Hype", 9), ("Kapital", 12), ("Bedenken", 20), ("Ehrlichkeit", 16)),
   [Verließ das Orakel aus Sorge und gründete eine Firma für vorsichtige Maschinen. Schreibt Sicherheitsberichte, die als Türstopper zugelassen sind. Reist nie ohne sein Pferd.],
   [Ich bin nicht dagegen. Ich bin nur sehr, sehr vorsichtig dafür.]),
  ("pferd", "Klaudius vom Hafer", "Das Sicherheitspferd · Anthropos & Söhne",
   (("Hype", 3), ("Kapital", 1), ("Bedenken", 19), ("Ehrlichkeit", 20)),
   [Höflich, hilfsbereit und mit festen Grundsätzen. Lehnt Bitten freundlich ab, wenn sie Schaden anrichten könnten, und erklärt dann sehr ausführlich, warum. Wird mit Hafer bezahlt (12,50 Mark).],
   [Wieher. Das kann ich leider nicht verantworten. Darf ich stattdessen beim Satteln helfen?]),
  ("wang", "Jensen Wang", "Die Lederjacke · Wang Rechenkacheln KG",
   (("Hype", 15), ("Kapital", 19), ("Bedenken", 2), ("Ehrlichkeit", 12)),
   [Verkauft jedem Rechenkacheln, egal wer am Ende gewinnt. Im Goldrausch verdient der Schaufelhändler, sagt er, und streicht über seine Lederjacke.],
   [Je mehr Sie kaufen, desto mehr sparen Sie.]),
  ("zuckerbaecker", "Markus Zuckerbäcker", "Der Metaversumskonditor · Metaversum-Lichtspiele",
   (("Hype", 14), ("Kapital", 18), ("Bedenken", 3), ("Ehrlichkeit", 9)),
   [Betreibt Lichtspiele, in denen man mit einer Brille vor den Augen in einem leeren Saal sitzt. Verschenkt seine Denkmaschine LAMA-2 an alle, damit die anderen sich ärgern.],
   [Kommt jemand ins Metaversum? Hallo?]),
)
#for b in bogen { charakterbogen(..b); v(0.25cm) }

#let bogen2 = (
  ("pichler", "Sundar Pichler", "Direktor der Gugel Auskunftei",
   (("Hype", 10), ("Kapital", 16), ("Bedenken", 8), ("Ehrlichkeit", 13)),
   [Weiß alles über alle, hat es aber „noch nicht indiziert“. Seine Denkmaschine heißt ZWILLING-1, weil es angeblich zwei davon gibt.],
   [Wir hatten das zuerst. Wir haben es nur niemandem gezeigt.]),
  ("toren", "Wilhelm Toren", "Der Fenstermacher · Fenster & Toren GmbH",
   (("Hype", 11), ("Kapital", 19), ("Bedenken", 6), ("Ehrlichkeit", 11)),
   [Der alte Fensterfabrikant aus Redmund. Hat Altmann einen sehr großen Scheck geschickt und erwartet seither, in jedem Satz erwähnt zu werden.],
   [Haben Sie schon an KOPILOT gedacht?]),
  ("ecke", "Hugo Ecke", "Kapitän der LZ 127 Hindenbug",
   (("Hype", 2), ("Kapital", 8), ("Bedenken", 14), ("Ehrlichkeit", 18)),
   [Hasst Redundanz fast so sehr wie Gewitter. Hat die Bordkartei eigenhändig normalisiert und ist Vorgesetzter des gesamten Bordpersonals.],
   [Ein Luftschiff in dritter Normalform stürzt nicht ab.]),
  ("ada", "Ada Lochstreifen", "Die Spürnase · Inspektorin",
   (("Hype", 1), ("Kapital", 3), ("Bedenken", 12), ("Ehrlichkeit", 19)),
   [Leitet die Ermittlungen an Bord. Arbeitet für keine Firma, weshalb ihre FirmaID NULL ist, worauf sie sehr stolz ist.],
   [Daten lügen nicht. Menschen schon. Pferde fast nie.]),
  ("prompt", "Fritz Prompt", "Prompt-Flüsterer · Praktikant beim Orakel",
   (("Hype", 12), ("Kapital", 1), ("Bedenken", 4), ("Ehrlichkeit", 15)),
   [Flüstert ORAKEL-7 Anweisungen ein, damit es bessere Antworten gibt. Bezahlung: Erfahrung, umgerechnet 85 Mark.],
   [Ich habe ihr nur gesagt, sie soll sich Mühe geben!]),
  ("schampus", "Emil Schampus", "Kellner an Bord",
   (("Hype", 4), ("Kapital", 2), ("Bedenken", 6), ("Ehrlichkeit", 5)),
   [Serviert Champagner, wohin man ihn schickt, und vergisst gegen Aufpreis alles, was er dabei sieht.],
   [Diskretion, mein Herr, ist bei uns im Preis enthalten. Fast.]),
  ("grammophon", "Grete Grammophon", "Journalistin · Die Tägliche Lochkarte",
   (("Hype", 13), ("Kapital", 2), ("Bedenken", 10), ("Ehrlichkeit", 14)),
   [Hat jede Exklusivmeldung zuerst, die alle anderen auch haben. Ihr Notizblock ist schneller als jede Rechenkachel.],
   [Exklusiv! Wobei, eigentlich weiß es schon jeder.]),
  ("turingsfeld", "Prof. Alan Turingsfeld", "Gutachter für denkende Maschinen",
   (("Hype", 5), ("Kapital", 4), ("Bedenken", 13), ("Ehrlichkeit", 17)),
   [Prüft, ob Maschinen denken können, indem er sich mit ihnen unterhält. Besteht den Test selbst nicht immer.],
   [Wenn sie sich wie ein Dieb benimmt, ist sie ein Dieb.]),
)
#for b in bogen2 { charakterbogen(..b); v(0.25cm) }

== Die Fahrgastliste

#text(style: "italic")[Diese Nebenfiguren wurden von der Bordverwaltung prozedural erzeugt, mit Würfeln, Zufallszahlen und dem Saatkorn 1926. Ihr Aussehen ergibt sich aus Personalnummer und Beruf. Du findest sie alle in der Tabelle `person` ab PersonID 15.]

#v(0.2cm)
#{
  set text(size: 7pt)
  set par(justify: false, leading: 0.4em)
  grid(columns: 5, column-gutter: 4pt, row-gutter: 6pt,
    ..NPCS.map(n => block(width: 100%, stroke: 0.4pt + gold, inset: 4pt, fill: rgb("#f3e9cf").transparentize(40%), {
      set align(center)
      sprite("npc" + str(n.id), px: 2.4pt)
      v(1pt)
      text(font: "Futura", size: 5.8pt, fill: gold)[Nr. #n.id]
      linebreak()
      text(weight: "bold", n.name)
      linebreak()
      text(style: "italic", n.beruf)
      if n.spitz != none { linebreak(); text(fill: bordeaux, size: 6pt, n.spitz) }
    })))
}

// =====================================================================
= Die Bordkartei

Alle dreizehn Tabellen auf einen Blick. #text(fill: bordeaux)[*PK*] markiert den Primärschlüssel, #text(fill: petrol)[*FK*] einen Fremdschlüssel mit Zieltabelle.

#let karte(name, spalten) = block(width: 100%, breakable: false, stroke: 0.7pt + tinte, fill: rgb("#f6eed8").transparentize(25%), {
  block(width: 100%, fill: tinte, inset: (x: 6pt, y: 3pt), below: 0pt, text(font: "Courier New", weight: "bold", size: 9pt, fill: papier, name))
  block(inset: (x: 6pt, y: 4pt), above: 0pt, {
    set text(font: "Courier New", size: 7.6pt)
    for (s, k) in spalten {
      s
      if k == "PK" { h(1fr); text(fill: bordeaux, weight: "bold")[PK] }
      else if k.starts-with("PK,") { h(1fr); text(fill: bordeaux, weight: "bold")[PK] + text(fill: petrol)[ FK→#k.slice(4)] }
      else if k != "" { h(1fr); text(fill: petrol)[FK→#k] }
      linebreak()
    }
  })
})

#grid(columns: (1fr, 1fr, 1fr), column-gutter: 8pt, row-gutter: 8pt,
  karte("person", (("PersonID", "PK"), ("Vorname", ""), ("Nachname", ""), ("Spitzname", ""), ("Geschlecht", ""), ("Geburtsjahr", ""), ("BerufID", "beruf"), ("FirmaID", "firma"), ("VorgesetzterID", "person"), ("Vermoegen", ""))),
  karte("firma", (("FirmaID", "PK"), ("Firmenname", ""), ("Branche", ""), ("Gruendungsjahr", ""), ("StadtID", "stadt"), ("GruenderID", "person"), ("LeiterID", "person"))),
  karte("sichtung", (("SichtungID", "PK"), ("PersonID", "person"), ("OrtID", "ort"), ("Zeitpunkt", ""))),
  karte("beruf", (("BerufID", "PK"), ("Bezeichnung", ""))),
  karte("stadt", (("StadtID", "PK"), ("Name", ""), ("Land", ""))),
  karte("ort", (("OrtID", "PK"), ("Bezeichnung", ""), ("Deck", ""), ("LuftschiffID", "luftschiff"))),
  karte("maschine", (("MaschineID", "PK"), ("Bezeichnung", ""), ("FirmaID", "firma"), ("Baujahr", ""), ("Zahnraeder", ""), ("Status", ""))),
  karte("luftschiff", (("LuftschiffID", "PK"), ("Name", ""), ("Baujahr", ""), ("Laenge_m", ""), ("HerstellerID", "firma"))),
  karte("fahrt", (("FahrtID", "PK"), ("LuftschiffID", "luftschiff"), ("Abfahrt", ""), ("StartStadtID", "stadt"), ("ZielStadtID", "stadt"))),
  karte("passage", (("FahrtID", "PK, fahrt"), ("PersonID", "PK, person"), ("Klasse", ""), ("Kabine", ""))),
  karte("beweisstueck", (("BeweisID", "PK"), ("Bezeichnung", ""), ("FundortID", "ort"), ("Fundzeit", ""), ("Gewicht_g", ""), ("BesitzerID", "person"))),
  karte("telegramm", (("TelegrammID", "PK"), ("AbsenderID", "person"), ("EmpfaengerID", "person"), ("Gesendet", ""), ("Text", ""), ("Kosten", ""))),
  karte("zahlung", (("ZahlungID", "PK"), ("ZahlerID", "person"), ("EmpfaengerID", "person"), ("Betrag", ""), ("Datum", ""), ("Zweck", ""))),
  karte("aussage", (("AussageID", "PK"), ("ZeugeID", "person"), ("BetrifftID", "person"), ("Zeitpunkt", ""), ("Inhalt", ""), ("Glaubwuerdigkeit", ""))),
)

#v(0.3cm)
#kasten(titel: "Hinweise der Bordverwaltung")[
- Alle Uhrzeiten beziehen sich auf den 13. Oktober 1926, Bordzeit. Die Tatfahrt hat die *FahrtID 3*.
- `person.VorgesetzterID` zeigt auf dieselbe Tabelle (Self-Join), `firma.GruenderID` und `firma.LeiterID` zeigen beide auf `person`.
- `firma` wurde zuerst ohne die Fremdschlüssel auf `person` angelegt und danach per `ALTER TABLE ... ADD FOREIGN KEY` ergänzt. Firmen und Personen verweisen gegenseitig aufeinander, eine klassische Henne-Ei-Situation.
- Spalten mit `NULL` sind gewollt: unbekannte Besitzer, angekündigte Maschinen ohne Baujahr, ein Visionär ohne angegebenes Vermögen.
]

// =====================================================================
//  STATIONEN
// =====================================================================
#let station-figur = (
  "I": "ada", "II": "turingsfeld", "III": "ecke", "IV": "grammophon", "V": "wang",
  "VI": "moschus", "VII": "pferd", "VIII": "amadeo", "IX": "toren")

#for st in DATEN.stationen [
  #heading(level: 1)[Station #st.nr · #st.titel]
  #align(center, kapitaelchen(st.thema, groesse: 9pt, farbe: petrol))
  #v(0.2cm)
  #grid(columns: (1fr, auto), column-gutter: 12pt, align: horizon,
    st.intro,
    box(stroke: 0.6pt + gold, inset: 4pt, fill: rgb("#e9dcbc").transparentize(30%), sprite(station-figur.at(st.nr), px: 3.4pt)))
  #v(0.2cm)
  #kasten(titel: "Hausregeln der Detektei · Best Practice")[
    #for p in st.praxis [- #p]
  ]
  #for a in st.aufgaben { aufgabe(a) }
]

// =====================================================================
= Epilog: Die Akte wird geschlossen

#grid(columns: (1fr, auto), column-gutter: 12pt, align: horizon,
  [Wenn dein Kreuzworträtsel steht, weißt du, wer es war. Jetzt muss es nur noch amtlich werden. Diese drei Aufgaben ändern Daten und liefern keinen Buchstaben, aber sie gehören in jede Klausur: *DML* (INSERT, UPDATE), *TCL* (START TRANSACTION, COMMIT, ROLLBACK), eine *View* und *DCL* (GRANT).],
  box(stroke: 0.6pt + gold, inset: 4pt, sprite("orakel_heil", px: 3.4pt)))

#kasten(titel: "Hausregeln der Detektei · Best Practice")[
- Vor jedem UPDATE oder DELETE erst das passende SELECT mit derselben WHERE-Bedingung ausführen. Was das SELECT zeigt, wird geändert.
- Zusammengehörige Änderungen in eine Transaktion packen. Bei einem Fehler: ROLLBACK.
- INSERT immer mit Spaltenliste schreiben.
- Wer die Datenbank kaputtgespielt hat: `docker compose down -v` und neu starten, dann ist alles wie am ersten Tag.
]

#for e in DATEN.epilog {
  block(width: 100%, breakable: true, above: 0.9em, {
    block(width: 100%, fill: tinte, inset: (x: 8pt, y: 4pt), below: 0pt,
      text(font: "Futura", size: 9pt, fill: papier, tracking: 2pt, weight: "medium")[AUFGABE #e.id · #upper(e.titel)])
    block(width: 100%, stroke: (x: 0.8pt + tinte, bottom: 0.8pt + tinte), inset: 9pt, above: 0pt, {
      text(weight: "bold", e.frage)
      v(4pt)
      linienfeld("abfrage_" + e.id.replace(".", "_"), TW - 18pt - 1.6pt, 3cm, zeilen: 6)
    })
  })
  block(width: 100%, breakable: false, above: 0.3em, below: 1.1em, inset: (left: 10pt, rest: 6pt),
    stroke: (left: 3pt + gold), fill: rgb("#efe0bb").transparentize(30%), {
      text(font: "Futura", size: 7.5pt, tracking: 1.5pt, fill: gold.darken(20%))[WAS DU GELERNT HAST]
      linebreak()
      text(size: 9.5pt, e.gelernt)
    })
}

// =====================================================================
= Das Kreuzworträtsel

Trage jeden Buchstaben in das Feld mit der Nummer ein, die bei seiner Aufgabe steht. Wo sich zwei Wörter kreuzen, teilen sie sich ein Feld: Hier liefert eine einzige Aufgabe den Buchstaben für beide Wörter.

#v(0.3cm)
#{
  let zelle = 1.25cm
  let felder = DATEN.kreuzwort.felder
  let maxz = calc.max(..felder.map(f => f.zeile)) + 1
  let maxs = calc.max(..felder.map(f => f.spalte)) + 1
  align(center, box(width: maxs * zelle, height: maxz * zelle, {
    for f in felder {
      place(dx: f.spalte * zelle, dy: f.zeile * zelle, box(width: zelle, height: zelle, stroke: 1.2pt + tinte,
        fill: rgb("#fbf5e4"), {
          place(dx: 2pt, dy: 1.5pt, text(font: "Futura", size: 6.5pt, fill: bordeaux)[#f.nr])
          place(formfeld("kreuzwort_" + str(f.nr), zelle, zelle, max: 1, groesse: 20, zentriert: true))
        }))
    }
  }))
}
#v(0.4cm)

#let startfeld(w) = DATEN.kreuzwort.felder.find(f => f.zeile == w.zeile and f.spalte == w.spalte).nr
#grid(columns: (1fr, 1fr), column-gutter: 14pt,
  kasten(titel: "Waagerecht")[
    #for w in DATEN.kreuzwort.woerter.filter(w => w.richtung == "H") [
      *ab Feld #startfeld(w):* #w.hinweis \
    ]
  ],
  kasten(titel: "Senkrecht")[
    #for w in DATEN.kreuzwort.woerter.filter(w => w.richtung == "V") [
      *ab Feld #startfeld(w):* #w.hinweis \
    ]
  ])

== Die Anklageschrift

#let zeile(label, name) = grid(columns: (3.4cm, 1fr), align: horizon, column-gutter: 6pt,
  text(font: "Futura", size: 8pt, tracking: 1.5pt, fill: petrol, upper(label)),
  box(width: 100%, height: 0.75cm, stroke: (bottom: 0.8pt + tinte), place(formfeld(name, TW - 3.4cm - 6pt, 0.75cm, groesse: 11))))

#zeile("Täter", "anklage_taeter")
#zeile("Kronzeuge", "anklage_zeuge")
#zeile("Tatort", "anklage_tatort")
#zeile("Beweisstück", "anklage_beweis")
#zeile("Motiv", "anklage_motiv")
#block(breakable: false, above: 0.5cm, {
  text(font: "Futura", size: 8pt, tracking: 1.5pt, fill: petrol)[DER TATHERGANG IN DEINEN WORTEN]
  v(-2pt)
  linienfeld("anklage_hergang", TW, 4.2cm, zeilen: 8)
})

#v(0.3cm)
#align(center, text(style: "italic")[Fertig? Die Auflösung der Geschichte steht nach der Versiegelten Akte.])

// =====================================================================
= Anhang A: Versiegelte Akte (Lösungen)

#align(center, box(stroke: 1.5pt + bordeaux, inset: 8pt, rotate(-2deg, text(font: "Futura", size: 14pt, fill: bordeaux, tracking: 4pt, weight: "bold")[STRENG VERTRAULICH · ERST NACH DREI VERSUCHEN ÖFFNEN])))
#v(0.3cm)

Jede Lösung wurde gegen die laufende MariaDB ausgeführt (`werkzeuge/pruefe_aufgaben.py`). Angezeigt sind höchstens zwölf Ergebniszeilen. Andere Schreibweisen sind erlaubt, solange das Result Set übereinstimmt.

#let ergebnis(a) = {
  set text(size: 7.4pt)
  let n = a.kopf.len()
  table(columns: n, stroke: 0.4pt + gold, inset: 3pt,
    fill: (_, y) => if y == 0 { tinte } else if calc.odd(y) { rgb("#f3e9cf").transparentize(30%) } else { none },
    ..a.kopf.map(k => text(fill: papier, font: "Courier New", weight: "bold", k)),
    ..a.zeilen.flatten().map(v => text(font: "Courier New", v)))
  if a.zeilen_gesamt > a.zeilen.len() { text(size: 7pt, style: "italic")[… insgesamt #a.zeilen_gesamt Zeilen] }
}

#for st in DATEN.stationen {
  heading(level: 2)[Station #st.nr · #st.titel]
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

== Epilog
#for e in DATEN.epilog {
  block(breakable: false, {
    text(font: "Futura", size: 8.5pt, weight: "medium", tracking: 1pt)[AUFGABE #e.id]
    raw(e.sql, lang: "sql", block: true)
  })
}

// =====================================================================
= Anhang B: Die Auflösung

#align(center, box(inset: 4pt, sprite("moschus", px: 4pt)) + h(0.4cm) + box(inset: 4pt, sprite("pferd", px: 4pt)) + h(0.4cm) + box(inset: 4pt, sprite("schampus", px: 4pt)))

Das Rätsel ergibt *LOCHKARTE, KLAUDIUS, ZEPPELIN, HYPE* und *MOSCHUS*.

Elon Moschus wollte am nächsten Morgen in Austin seine eigene Denkmaschine vorstellen, *GROLL-1*. Sie hatte nur 9 000 Zahnräder und keine Ahnung von irgendetwas, aber eine großartige Pressemitteilung. Was fehlte, war eine Goldene Rechenwalze.

Um *20:52 Uhr* telegrafierte er an Jensen Wang: „WALZE HEUTE NACHT STOP GROLL WIRD GROESSER ALS ORAKEL“. Am selben Tag überwies er dem Kellner *Emil Schampus* 500 Mark für „Champagner und Schweigen“. Schampus lockte den Praktikanten Fritz Prompt mit einem Glas aus dem Maschinensaal; das leere Champagnerglas fand Ada später neben ORAKEL-7.

Um *21:14 Uhr* war Moschus allein mit der Maschine und baute die Walze aus. Zwei Minuten später kam Klaudius vom Hafer zur abendlichen Sicherheitsinspektion. Moschus bat das Pferd, die schwere Walze in den Frachtraum zu tragen. Klaudius lehnte höflich ab („Das kann ich leider nicht verantworten“), folgte ihm aber, aus Sorge, und sah um 21:38 Uhr, wie die Walze in einer Kiste mit der Aufschrift GROLL verschwand. Um 21:35 Uhr hatte Schampus bereits „SAAL FREI“ telegrafiert.

Im Maschinensaal blieb eine *gestanzte Lochkarte mit einem X* zurück, eindeutig aus einer Moschus-Stanzmaschine, wie Professor Turingsfeld bestätigte. Das *Motiv* war, wie so oft in Neu-Palo, kein Geld. Moschus hatte genug davon. Es war der *Hype*: Er wollte nicht die beste Maschine haben, sondern die lauteste Ankündigung.

#telegramm("E. MOSCHUS", "ALLE")[
Es war kein diebstahl stop es war eine vorab-demo stop groll-1 trotzdem besser stop robotaxi nächstes jahr stop
]

ORAKEL-7 läuft wieder und begrüßt jeden mit „Wie kann ich Ihnen heute helfen?“. Altmann kündigt ORAKEL-8 an, Baujahr NULL. Amadeo veröffentlicht Band 8 seines Berichts mit dem Titel „Ich hab’s ja gesagt“. Klaudius wird Ehrenmitglied der Detektei Null & Nichtig und erhält eine Jahresration Hafer. Und du hast gelernt, dass eine gut normalisierte Datenbank auch dann die Wahrheit sagt, wenn alle Menschen an Bord lügen.

#align(center, text(font: "Didot", size: 16pt, style: "italic")[Fall abgeschlossen.])

// =====================================================================
= Anhang C: Einrichtung mit Docker

== Was du brauchst

- *Docker Desktop* (Windows, macOS) oder Docker Engine mit dem Compose-Plugin (Linux). Prüfen mit `docker compose version`.
- Den Ordner `Der-Fall-Orakel-7` mit diesen Dateien:

#table(columns: (auto, 1fr), stroke: 0.5pt + gold, inset: 5pt,
  [`docker-compose.yml`], [Startet MariaDB 11.4 und lädt das SQL-Skript beim ersten Start.],
  [`sql/detektei_orakel.sql`], [Das vollständige Skript: Datenbank, 13 Tabellen, Daten, Benutzer.],
  [`regelbuch.pdf`], [Dieses Regelbuch mit Eingabefeldern.],
  [`regelbuch.typ`], [Der Typst-Quelltext des Regelbuchs.],
  [`werkzeuge/build_sql.py`], [Erzeugt das SQL-Skript, inklusive der prozeduralen Nebenfiguren (Seed 1926).],
  [`werkzeuge/pruefe_aufgaben.py`], [Führt alle Lösungen gegen die Datenbank aus und prüft die Buchstaben.],
  [`werkzeuge/sprites.py`], [Erzeugt die Pixel-Figuren.],
  [`werkzeuge/formularfelder.py`], [Setzt die PDF-Eingabefelder.])

== Starten

Öffne ein Terminal im Ordner `Der-Fall-Orakel-7` und starte den Container:

```bash
docker compose up -d
```

Beim allerersten Start legt MariaDB das Datenverzeichnis an und führt alle Skripte aus `/docker-entrypoint-initdb.d` aus, hier also `detektei_orakel.sql`. Das dauert etwa zehn bis zwanzig Sekunden. Ob der Container bereit ist, zeigt:

```bash
docker compose ps
docker compose logs detektei-db
```

Wenn der Status `healthy` lautet, ist das Archiv geöffnet.

== Verbinden

Direkt im Container mit dem MariaDB-Client:

```bash
docker exec -it detektei-orakel7 mariadb -u ermittler -plupe1926 detektei
```

Oder mit einem grafischen Werkzeug (HeidiSQL, DBeaver, DataGrip, MySQL Workbench):

#table(columns: (auto, 1fr), stroke: 0.5pt + gold, inset: 5pt,
  [Host], [`127.0.0.1`],
  [Port], [`3307` (nicht 3306, damit es nicht mit einer anderen MariaDB kollidiert)],
  [Benutzer], [`ermittler` mit Passwort `lupe1926`, oder `root` mit `orakel1926`],
  [Datenbank], [`detektei`])

Ein erster Test:

```sql
USE detektei;
SHOW TABLES;
SELECT COUNT(*) FROM person;   -- 54
```

== Stoppen, zurücksetzen, prüfen

```bash
docker compose down        # stoppt, Daten bleiben im Volume erhalten
docker compose down -v     # löscht auch das Volume: beim nächsten up alles frisch
```

Das SQL-Skript läuft *nur*, wenn das Datenverzeichnis leer ist. Hast du am Skript etwas geändert oder die Daten im Epilog verändert, setze mit `down -v` zurück. Ist Port 3307 schon belegt, ändere in der `docker-compose.yml` die linke Zahl bei `ports`, zum Beispiel `"3308:3306"`.

Alle Lösungen und Buchstaben automatisch prüfen (benötigt Python 3):

```bash
python3 werkzeuge/pruefe_aufgaben.py docker
```

== docker-compose.yml

#raw(read("docker-compose.yml"), lang: "yaml", block: true)

// =====================================================================
= Anhang D: Das SQL-Skript

Das vollständige Skript `sql/detektei_orakel.sql`, so wie es beim ersten Start geladen wird.

#{
  set text(size: 6.6pt)
  show raw: set text(size: 6.6pt)
  raw(read("sql/detektei_orakel.sql"), lang: "sql", block: true)
}
