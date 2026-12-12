#!/usr/bin/env python3
"""Erzeugt die Vorschaubilder in bilder/ (benötigt pymupdf und pillow)."""
import json
from pathlib import Path
import pymupdf
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "bilder"
OUT.mkdir(exist_ok=True)
doc = pymupdf.open(ROOT / "regelbuch.pdf")


def seite(anfang):
    for i, p in enumerate(doc):
        if p.get_text().startswith(anfang):
            return i
    raise SystemExit(f"Seite nicht gefunden: {anfang}")


seiten = {"titel": 0, "prolog": seite("Prolog"), "figuren": seite("Dramatis"), "fahrgaeste": seite("Nr. 15"),
          "bordkartei": seite("Die Bordkartei"), "station": seite("Station VI"),
          "kreuzwort": seite("Das Kreuzwort"), "loesungen": seite("Anhang A")}
for name, i in seiten.items():
    doc[i].get_pixmap(dpi=110).save(OUT / f"seite_{name}.png")

S = json.loads((ROOT / "werkzeuge" / "sprites.json").read_text(encoding="utf-8"))


def bild(name, px):
    s = S[name]
    im = Image.new("RGBA", (16 * px, 20 * px), (0, 0, 0, 0))
    for y, row in enumerate(s["rows"]):
        for x, ch in enumerate(row):
            if ch != ".":
                c = s["palette"][ch]
                farbe = tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) + (255,)
                im.paste(farbe, (x * px, y * px, (x + 1) * px, (y + 1) * px))
    return im


def blatt(namen, px, spalten, datei):
    gap = 8
    zeilen = (len(namen) + spalten - 1) // spalten
    im = Image.new("RGBA", (spalten * (16 * px + gap) + gap, zeilen * (20 * px + gap) + gap), (239, 227, 198, 255))
    for i, n in enumerate(namen):
        im.alpha_composite(bild(n, px), (gap + (i % spalten) * (16 * px + gap), gap + (i // spalten) * (20 * px + gap)))
    im.save(OUT / datei)


haupt = ["spieler", "ada", "moschus", "altmann", "amadeo", "pferd", "wang", "zuckerbaecker", "pichler",
         "toren", "ecke", "prompt", "schampus", "grammophon", "turingsfeld", "orakel"]
blatt(haupt, 10, 8, "figuren_hauptrollen.png")
blatt([k for k in S if k.startswith("npc")], 6, 10, "figuren_fahrgaeste.png")
print("Bilder geschrieben nach", OUT)
