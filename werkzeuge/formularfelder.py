#!/usr/bin/env python3
"""Kompiliert das Regelbuch und setzt echte PDF-Eingabefelder (AcroForm).

Typst kennt (noch) keine Formularfelder. Darum markiert regelbuch.typ jede
Feldposition mit <formfeld>-Metadaten; dieses Skript liest sie per
`typst query` aus und legt mit PyMuPDF die Felder an.

Aufruf (im Ordner Der-Fall-Orakel-7):
    pip install pymupdf
    python3 werkzeuge/formularfelder.py
"""
import json, subprocess, sys
from pathlib import Path
import pymupdf

ROOT = Path(__file__).resolve().parent.parent
roh = ROOT / "werkzeuge" / "regelbuch_ohne_felder.pdf"
ziel = ROOT / "regelbuch.pdf"

subprocess.run(["typst", "compile", str(ROOT / "regelbuch.typ"), str(roh)], check=True)
felder = json.loads(subprocess.run(
    ["typst", "query", str(ROOT / "regelbuch.typ"), "<formfeld>", "--field", "value"],
    check=True, capture_output=True, text=True).stdout)

doc = pymupdf.open(roh)
namen = set()
for f in felder:
    if f["name"] in namen:
        sys.exit(f"Feldname doppelt: {f['name']}")
    namen.add(f["name"])
    seite = doc[f["seite"] - 1]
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
    annot = seite.add_widget(w)
    if f["zentriert"]:
        doc.xref_set_key(annot.xref, "Q", "1")   # Ausrichtung zentriert
doc.need_appearances(True)
doc.save(ziel, garbage=3, deflate=True)
roh.unlink()
print(f"{len(felder)} Eingabefelder gesetzt -> {ziel}")
