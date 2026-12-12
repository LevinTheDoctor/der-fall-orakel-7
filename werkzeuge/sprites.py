#!/usr/bin/env python3
"""Erzeugt die Pixel-Figuren (werkzeuge/sprites.json) für das Regelbuch.

Jede Figur wird aus Bausteinen zusammengesetzt: Kopf, Frisur, Hut, Bart,
Brille, Kleidung, Accessoire. Die Hauptfiguren sind fest eingestellt, die
Nebenfiguren werden pro PersonID zufällig (Seed = PersonID) gewürfelt.
"""
import json
import random
from pathlib import Path

HERE = Path(__file__).resolve().parent
W, H = 16, 20

HAUT = ["#f1c9a0", "#e0ac7e", "#c68a5c", "#9a6440", "#f5d6b8"]
HAAR = ["#2b2118", "#5a3a22", "#8c5a2b", "#c9a15a", "#d9d2c0", "#7a2e1c", "#111111"]
STOFF = ["#2e3b4e", "#4a3b2a", "#6b2d2d", "#2f4a3f", "#3a3a3a", "#5c4f7a", "#7a6a4a", "#1f2a36"]
GOLD = "#c9a14a"


class Bild:
    def __init__(self):
        self.px = [[None] * W for _ in range(H)]

    def set(self, x, y, c):
        if 0 <= x < W and 0 <= y < H:
            self.px[y][x] = c

    def rect(self, x0, y0, x1, y1, c):
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                self.set(x, y, c)

    def get(self, x, y):
        return self.px[y][x] if 0 <= x < W and 0 <= y < H else None

    def umriss(self, farbe="#1a1410"):
        neu = [row[:] for row in self.px]
        for y in range(H):
            for x in range(W):
                if self.px[y][x] is None and any(
                        self.get(x + dx, y + dy) not in (None, farbe)
                        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    neu[y][x] = farbe
        self.px = neu

    def export(self):
        pal, rows = {}, []
        keys = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        for row in self.px:
            s = ""
            for c in row:
                if c is None:
                    s += "."
                else:
                    if c not in pal:
                        pal[c] = keys[len(pal)]
                    s += pal[c]
            rows.append(s)
        return {"palette": {v: k for k, v in pal.items()}, "rows": rows}


def figur(haut, haar, frisur, jacke, hemd="#efe6d2", hut=None, hutfarbe="#1f1a16",
          bart=None, brille=None, hals=None, extra=None, augen="#1a1410", mund="#8a4a3a"):
    b = Bild()
    # Körper
    b.rect(3, 14, 12, 19, jacke)
    b.rect(2, 16, 13, 19, jacke)
    b.rect(7, 14, 8, 16, hemd)
    b.set(6, 14, hemd); b.set(9, 14, hemd)
    # Hals und Kopf
    b.rect(7, 12, 8, 13, haut)
    b.rect(4, 5, 11, 11, haut)
    b.rect(5, 4, 10, 4, haut)
    b.rect(5, 12, 10, 12, haut) if bart == "voll" else None
    b.set(3, 8, haut); b.set(12, 8, haut)          # Ohren
    b.set(6, 8, augen); b.set(9, 8, augen)          # Augen
    b.rect(7, 10, 8, 10, mund)                       # Mund
    # Frisur
    if frisur == "kurz":
        b.rect(4, 3, 11, 4, haar); b.set(4, 5, haar); b.set(11, 5, haar)
    elif frisur == "scheitel":
        b.rect(4, 3, 11, 4, haar); b.rect(4, 5, 6, 5, haar); b.set(11, 5, haar); b.set(8, 3, haut)
    elif frisur == "locken":
        b.rect(3, 2, 12, 4, haar); b.rect(3, 5, 4, 7, haar); b.rect(11, 5, 12, 7, haar)
        for x in (3, 6, 9, 12):
            b.set(x, 1, haar)
    elif frisur == "glatze":
        b.rect(3, 6, 4, 8, haar); b.rect(11, 6, 12, 8, haar)
    elif frisur == "bob":
        b.rect(3, 3, 12, 4, haar); b.rect(3, 5, 4, 11, haar); b.rect(11, 5, 12, 11, haar)
    elif frisur == "dutt":
        b.rect(4, 3, 11, 4, haar); b.rect(6, 1, 9, 2, haar); b.rect(3, 5, 4, 8, haar); b.rect(11, 5, 12, 8, haar)
    elif frisur == "lang":
        b.rect(3, 3, 12, 4, haar); b.rect(2, 5, 4, 14, haar); b.rect(11, 5, 13, 14, haar)
    elif frisur == "pomade":
        b.rect(4, 3, 11, 4, haar); b.set(4, 5, haar); b.set(11, 5, haar); b.set(6, 3, "#ffffff")
    # Bart
    if bart == "schnurr":
        b.rect(6, 9, 9, 9, haar)
    elif bart == "voll":
        b.rect(4, 9, 11, 12, haar); b.rect(7, 10, 8, 10, mund)
    elif bart == "kinn":
        b.rect(6, 11, 9, 12, haar)
    # Brille
    if brille == "rund":
        for x0 in (5, 8):
            b.rect(x0, 7, x0 + 2, 9, "#d8e8ea")        # Gläser
            b.rect(x0, 7, x0 + 2, 7, "#3a3030")        # Fassung oben
        b.set(6, 8, augen); b.set(9, 8, augen)
    elif brille == "monokel":
        b.rect(8, 7, 10, 9, GOLD); b.set(9, 8, augen); b.set(10, 10, GOLD); b.set(10, 11, GOLD)
    elif brille == "vr":
        b.rect(4, 7, 11, 9, "#2b2b2b"); b.rect(5, 8, 10, 8, "#5fd0e0")
    # Hut
    if hut == "zylinder":
        b.rect(5, 0, 10, 3, hutfarbe); b.rect(3, 4, 12, 4, hutfarbe); b.rect(5, 3, 10, 3, "#efe6d2")
    elif hut == "fedora":
        b.rect(5, 1, 10, 3, hutfarbe); b.rect(2, 4, 13, 4, hutfarbe); b.rect(5, 3, 10, 3, "#6b2d2d")
    elif hut == "kapitaen":
        b.rect(4, 1, 11, 3, "#f2efe6"); b.rect(3, 4, 12, 4, "#1f2a36"); b.set(7, 2, GOLD); b.set(8, 2, GOLD)
    elif hut == "muetze":
        b.rect(4, 2, 11, 4, hutfarbe); b.rect(10, 4, 13, 4, hutfarbe)
    elif hut == "melone":
        b.rect(5, 1, 10, 3, hutfarbe); b.rect(4, 2, 11, 3, hutfarbe); b.rect(3, 4, 12, 4, hutfarbe)
    elif hut == "glocke":   # Cloche, der Damenhut der Zwanziger
        b.rect(4, 1, 11, 5, hutfarbe); b.rect(3, 4, 4, 6, hutfarbe); b.set(10, 3, GOLD)
    elif hut == "schirm":   # Augenschirm der Lochkartenstanzer
        b.rect(3, 5, 12, 5, "#3f7a4a"); b.rect(4, 4, 11, 4, "#5fa06a")
    elif hut == "kopfhoerer":
        b.rect(3, 6, 3, 9, "#3a3a3a"); b.rect(12, 6, 12, 9, "#3a3a3a"); b.rect(4, 2, 11, 2, "#3a3a3a")
    # Hals
    if hals == "krawatte":
        b.rect(7, 14, 8, 18, "#7a1f1f")
    elif hals == "fliege":
        b.set(6, 14, "#1a1410"); b.set(9, 14, "#1a1410"); b.rect(7, 14, 8, 14, "#3a1a1a")
    elif hals == "schal":
        b.rect(5, 13, 10, 14, "#b08a3a")
    elif hals == "rolli":
        b.rect(6, 13, 9, 16, jacke); b.rect(6, 13, 9, 13, "#4a4a4a")
    # Extras
    if extra == "lupe":
        b.rect(13, 12, 15, 14, GOLD); b.set(14, 13, "#cfe3e8"); b.set(13, 15, "#4a3b2a"); b.set(12, 16, "#4a3b2a")
    elif extra == "manuskript":
        b.rect(11, 15, 14, 19, "#efe6d2"); b.rect(11, 15, 14, 15, "#7a1f1f")
    elif extra == "tablett":
        b.rect(11, 15, 15, 15, "#b8b8b8"); b.set(13, 13, "#e8d070"); b.set(13, 14, "#e8d070")
    elif extra == "zigarre":
        b.rect(9, 10, 11, 10, "#6b4a2a"); b.set(12, 10, "#e07030")
    elif extra == "rakete":
        b.rect(13, 11, 14, 16, "#d8d8d8"); b.set(13, 10, "#c03030"); b.set(14, 10, "#c03030")
        b.set(12, 16, "#c03030"); b.set(15, 16, "#c03030"); b.set(13, 17, "#f0a030"); b.set(14, 17, "#f0a030")
    elif extra == "notizblock":
        b.rect(11, 15, 13, 18, "#f2efe6"); b.set(14, 14, "#3a3030"); b.set(14, 15, "#3a3030")
    elif extra == "zettel":
        b.rect(11, 14, 13, 16, "#f2efe6"); b.set(12, 15, "#3a3030")
    elif extra == "reissverschluss":
        b.rect(8, 15, 8, 19, "#9a9a9a"); b.set(4, 16, "#5a5a5a"); b.set(11, 16, "#5a5a5a")
    elif extra == "knoepfe":
        for y in (15, 17, 19):
            b.set(5, y, GOLD); b.set(10, y, GOLD)
    elif extra == "overall":
        b.rect(5, 14, 10, 19, "#3b5a7a"); b.set(5, 14, GOLD); b.set(10, 14, GOLD)
    elif extra == "nadelstreifen":
        for x in (4, 6, 9, 11):
            b.rect(x, 15, x, 19, "#7a7a7a")
    b.umriss()
    return b


def pferd():
    """Klaudius vom Hafer, das Sicherheitspferd (mit Schutzdecke)."""
    rows = [
        "................",
        "......bb..bb....",
        "......bbbbbb....",
        ".....bbbbbbbm...",
        "....bbbbbbbbmm..",
        "...bbbebbbbbmm..",
        "..bbbbbbbbbbmm..",
        ".bbbbbbbbbbbmm..",
        ".nnbbbbbbbbbmm..",
        ".nnnbbbbbbbbmmm.",
        "..nnbb.bbbbbbmm.",
        "......bbbbbbbmm.",
        "......bbbbbbbb..",
        ".....ddddddddd..",
        ".....dggdddggd..",
        ".....ddddAdddd..",
        ".....dddddddddd.",
        ".....bb.....bb..",
        ".....bb.....bb..",
        ".....hh.....hh..",
    ]
    pal = {"b": "#8a5a32", "m": "#2b2118", "e": "#1a1410", "n": "#c9a07a", "d": "#2f4a3f",
           "g": GOLD, "A": "#f2efe6", "h": "#3a3030"}
    b = Bild()
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch != ".":
                b.set(x, y, pal[ch])
    b.umriss()
    return b


def orakel(defekt=True):
    """ORAKEL-7, die Denkmaschine der Offenes Orakel AG."""
    b = Bild()
    b.rect(2, 2, 13, 19, "#5a4a32")
    b.rect(3, 3, 12, 8, "#2b2620")
    for i, x in enumerate(range(4, 12, 2)):
        b.set(x, 4, ["#e8c060", "#60c0a0", "#e06050", "#e8c060"][i])
        b.set(x + 1, 6, ["#60c0a0", "#e8c060", "#e8c060", "#e06050"][i])
    b.rect(4, 10, 11, 13, "#1a1410" if defekt else GOLD)   # Walzenschacht
    if defekt:
        b.rect(5, 11, 10, 12, "#3a3030")
    b.rect(3, 15, 12, 15, GOLD)
    for x in range(4, 12, 2):
        b.rect(x, 16, x, 18, "#8a7a5a")
    b.rect(6, 0, 9, 1, GOLD)
    b.set(1, 6, "#8a7a5a"); b.set(14, 6, "#8a7a5a")
    b.umriss()
    return b


HAUPT = {
    "spieler":     figur(HAUT[0], "#1a1410", "kurz", "#4a3b2a", hut="fedora", hutfarbe="#2b2620",
                         hals="schal", extra="lupe", augen="#f2efe6"),
    "ada":         figur(HAUT[0], HAAR[5], "bob", "#7a6a4a", hut="glocke", hutfarbe="#2f4a3f",
                         hals="schal", extra="lupe"),
    "moschus":     figur(HAUT[4], HAAR[1], "kurz", "#1f1a16", hut="zylinder", hals="krawatte",
                         extra="rakete", mund="#ffffff"),
    "altmann":     figur(HAUT[0], HAAR[2], "scheitel", "#6a6a6a", hals="rolli", augen="#2b4a6a"),
    "amadeo":      figur(HAUT[1], HAAR[0], "locken", "#5a4a2a", brille="rund", hals="krawatte",
                         extra="manuskript"),
    "pferd":       pferd(),
    "wang":        figur(HAUT[1], HAAR[6], "pomade", "#151515", hemd="#151515", extra="reissverschluss"),
    "zuckerbaecker": figur(HAUT[4], HAAR[1], "kurz", "#4a4a4a", hemd="#4a4a4a", brille="vr"),
    "pichler":     figur(HAUT[2], HAAR[6], "glatze", "#2e3b4e", hals="krawatte", brille="rund"),
    "toren":       figur(HAUT[4], HAAR[3], "scheitel", "#5c4f7a", brille="rund", hals="krawatte"),
    "ecke":        figur(HAUT[1], HAAR[4], "kurz", "#1f2a36", hut="kapitaen", bart="voll", extra="knoepfe"),
    "prompt":      figur(HAUT[0], HAAR[3], "kurz", "#6b4a2a", hut="muetze", hutfarbe="#5a4a3a",
                         extra="zettel"),
    "schampus":    figur(HAUT[0], HAAR[0], "pomade", "#151515", bart="schnurr", hals="fliege",
                         extra="tablett"),
    "grammophon":  figur(HAUT[4], HAAR[1], "dutt", "#6b2d2d", hut="glocke", hutfarbe="#7a1f1f",
                         extra="notizblock"),
    "turingsfeld": figur(HAUT[0], HAAR[4], "glatze", "#6b5a3a", brille="monokel", hals="fliege"),
    "orakel":      orakel(True),
    "orakel_heil": orakel(False),
}

# Beruf -> Kleidungsvorgaben für die Nebenfiguren
BERUF_STIL = {
    "Kellner": dict(jacke="#151515", hals="fliege", extra="tablett"),
    "Maschinist": dict(hut="muetze", extra="overall"),
    "Stewardess": dict(jacke="#1f2a36", hut="glocke", hutfarbe="#1f2a36", hals="schal"),
    "Telegrafistin": dict(hut="kopfhoerer", extra="notizblock"),
    "Lochkartenstanzer": dict(hut="schirm", extra="zettel"),
    "Risikokapitalgeber": dict(hut="zylinder", extra="zigarre", hals="krawatte"),
    "Börsenmakler": dict(hut="melone", extra="nadelstreifen", hals="krawatte"),
    "Zigarrenverkäufer": dict(hut="muetze", extra="zigarre"),
    "Prompt-Flüsterer": dict(hut="muetze", extra="zettel"),
}


def nebenfigur(pid, beruf, weiblich):
    r = random.Random(pid * 7919)
    stil = dict(BERUF_STIL.get(beruf, {}))
    if weiblich:
        frisur = r.choice(["bob", "dutt", "lang", "bob"])
        bart = None
    else:
        frisur = r.choice(["kurz", "scheitel", "glatze", "pomade", "locken"])
        bart = r.choice([None, None, "schnurr", "kinn", "voll"])
    if stil.get("hut") == "glocke" and not weiblich:
        stil.pop("hut")
    kw = dict(haut=r.choice(HAUT), haar=r.choice(HAAR), frisur=frisur,
              jacke=stil.pop("jacke", r.choice(STOFF)), bart=bart,
              brille=r.choice([None, None, None, "rund", "monokel"]),
              hals=stil.pop("hals", r.choice([None, "krawatte", "fliege", "schal"])))
    kw.update(stil)
    if "hut" in kw and kw["hut"] in ("muetze", "melone", "zylinder") and "hutfarbe" not in kw:
        kw["hutfarbe"] = r.choice(["#1f1a16", "#4a3b2a", "#2e3b4e", "#5a4a3a"])
    return figur(**kw)


if __name__ == "__main__":
    out = {k: v.export() for k, v in HAUPT.items()}
    npcs = json.loads((HERE / "npcs.json").read_text(encoding="utf-8"))
    for n in npcs:
        weiblich = n["geschlecht"] == "w"
        out[f"npc{n['id']}"] = nebenfigur(n["id"], n["beruf"], weiblich).export()
    (HERE / "sprites.json").write_text(json.dumps(out, ensure_ascii=False), encoding="utf-8")
    print(len(out), "Figuren geschrieben")
