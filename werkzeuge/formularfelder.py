#!/usr/bin/env python3
"""Kompiliert Regelbuch und Kapitel Zwei und setzt echte PDF-Eingabefelder (AcroForm).

Typst kennt (noch) keine Formularfelder. Darum markieren die .typ-Dateien jede
Feldposition mit <formfeld>-Metadaten; dieses Skript liest sie per
`typst query` aus und legt mit PyMuPDF die Felder an. Zusätzlich setzt es
PDF-JavaScript, das eingetragene Buchstaben automatisch ins Kreuzworträtsel
bzw. ins Lösungswort übernimmt (Acrobat Reader, Chrome, Edge, Foxit; nicht
macOS Vorschau).

Aufruf (im Ordner Der-Fall-Orakel-7):
    pip install pymupdf
    python3 werkzeuge/formularfelder.py
"""
import json, subprocess, sys
from pathlib import Path
import pymupdf

ROOT = Path(__file__).resolve().parent.parent
daten = json.loads((ROOT / "werkzeuge" / "aufgaben.json").read_text(encoding="utf-8"))

JS_GROSS = "event.change = event.change.toUpperCase();"
JS_UEBERNAHME = (
    'var q = this.getField("{quelle}");'
    'if (q && q.valueAsString !== "") {{ event.value = q.valueAsString.toUpperCase(); }}'
    'else {{ event.value = event.target.valueAsString; }}'
)

# Zielfeld -> Quellfeld
ZUORDNUNG = {}
for st in daten["stationen"]:
    for a in st["aufgaben"]:
        ZUORDNUNG[f"kreuzwort_{a['feld']}"] = "buchstabe_" + a["id"].replace(".", "_")
for st in daten["kapitel2"]["stationen"]:
    for a in st["aufgaben"]:
        ZUORDNUNG[f"k2_loesung_{a['feld']}"] = "k2_buchstabe_" + a["id"].replace(".", "_")


def baue(typ_datei, pdf_datei):
    roh = ROOT / "werkzeuge" / (pdf_datei + ".roh.pdf")
    ziel = ROOT / pdf_datei
    subprocess.run(["typst", "compile", str(ROOT / typ_datei), str(roh)], check=True)
    felder = json.loads(subprocess.run(
        ["typst", "query", str(ROOT / typ_datei), "<formfeld>", "--field", "value"],
        check=True, capture_output=True, text=True).stdout)
    doc = pymupdf.open(roh)
    namen = set()
    for f in felder:
        if f["name"] in namen:
            sys.exit(f"Feldname doppelt: {f['name']}")
        namen.add(f["name"])
        w = pymupdf.Widget()
        w.field_type = pymupdf.PDF_WIDGET_TYPE_TEXT
        w.field_name = f["name"]
        w.rect = pymupdf.Rect(f["x"], f["y"], f["x"] + f["b"], f["y"] + f["h"])
        w.text_font = "Cour"
        w.text_fontsize = f["groesse"] or 0
        w.text_color = (0.17, 0.15, 0.13)
        w.fill_color = None
        w.border_width = 0
        if f["mehrzeilig"]:
            w.field_flags |= pymupdf.PDF_TX_FIELD_IS_MULTILINE
        if f["max"]:
            w.text_maxlen = f["max"]
            w.script_stroke = JS_GROSS
        if f["name"] in ZUORDNUNG:
            w.script_calc = JS_UEBERNAHME.format(quelle=ZUORDNUNG[f["name"]])
        annot = doc[f["seite"] - 1].add_widget(w)
        if f["zentriert"]:
            doc.xref_set_key(annot.xref, "Q", "1")   # Ausrichtung zentriert
    doc.need_appearances(True)
    doc.save(ziel, garbage=3, deflate=True)
    roh.unlink()
    print(f"{len(felder)} Eingabefelder gesetzt -> {ziel.name} ({len(doc)} Seiten)")


baue("regelbuch.typ", "regelbuch.pdf")
baue("kapitel2.typ", "kapitel2.pdf")
