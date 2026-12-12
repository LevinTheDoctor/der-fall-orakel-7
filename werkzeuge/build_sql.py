#!/usr/bin/env python3
"""Baut sql/detektei_orakel.sql und werkzeuge/npcs.json.

Hauptfiguren sind von Hand geschrieben, die Nebenfiguren (Fahrgäste,
Kellner, Maschinisten ...) werden prozedural mit festem Seed erzeugt.
Gleicher Seed = gleiche Datenbank = gleiche Lösungsbuchstaben.
"""
import json
import random
from pathlib import Path

SEED = 1926
rng = random.Random(SEED)
ROOT = Path(__file__).resolve().parent.parent


def q(v):
    if v is None:
        return "NULL"
    if isinstance(v, (int, float)):
        return str(v)
    return "'" + str(v).replace("'", "''") + "'"


def insert(table, cols, rows):
    out = [f"INSERT INTO {table} ({', '.join(cols)}) VALUES"]
    out.append(",\n".join("  (" + ", ".join(q(v) for v in r) + ")" for r in rows) + ";")
    return "\n".join(out)


# ------------------------------------------------------------------ Stammdaten
stadt = [
    (1, "Neu-Palo", "USA"),
    (2, "Austin", "USA"),
    (3, "Friedrichshafen", "Deutschland"),
    (4, "Lakehurst", "USA"),
    (5, "Redmund", "USA"),
    (6, "Berlin", "Deutschland"),
    (7, "Wien", "Österreich"),
]

beruf = [
    (1, "Industrieller"), (2, "Visionär"), (3, "Sicherheitsphilosoph"),
    (4, "Sicherheitspferd"), (5, "Rechenkachel-Fabrikant"), (6, "Lichtspiel-Magnat"),
    (7, "Auskunftei-Direktor"), (8, "Inspektorin"), (9, "Journalistin"),
    (10, "Kapitän"), (11, "Prompt-Flüsterer"), (12, "Kellner"),
    (13, "Maschinist"), (14, "Telegrafistin"), (15, "Risikokapitalgeber"),
    (16, "Lochkartenstanzer"), (17, "Stewardess"), (18, "Zigarrenverkäufer"),
    (19, "Börsenmakler"), (20, "Hellseherin"), (21, "Fensterfabrikant"),
    (22, "Gutachter"),
]

# FirmaID, Firmenname, Branche, Gruendungsjahr, StadtID, GruenderID, LeiterID
firma = [
    (1, "Offenes Orakel AG", "Denkmaschinen", 1915, 1, 1, 2),
    (2, "Moschus Raketen & Telegraphen", "Raketen", 1922, 2, 1, 1),
    (3, "Anthropos & Söhne", "Denkmaschinen", 1921, 1, 3, 3),
    (4, "Wang Rechenkacheln KG", "Rechenkacheln", 1913, 1, 5, 5),
    (5, "Metaversum-Lichtspiele", "Lichtspiele", 1924, 1, 6, 6),
    (6, "Gugel Auskunftei", "Auskunft", 1918, 1, 7, 7),
    (7, "Fenster & Toren GmbH", "Fenster", 1905, 5, 11, 11),
    (8, "Luftschiffbau Ecke", "Luftfahrt", 1908, 3, 12, 12),
    (9, "Die Tägliche Lochkarte", "Presse", 1920, 6, 9, 9),
    (10, "Groll-Werke", "Denkmaschinen", 1926, 2, 1, 1),
]

# PersonID, Vorname, Nachname, Spitzname, Geschlecht, Geburtsjahr, BerufID, FirmaID, VorgesetzterID, Vermoegen
person = [
    (1, "Elon", "Moschus", "Der Raketenbaron", "m", 1881, 1, 2, None, 250000000.00),
    (2, "Samuel", "Altmann", "Sam", "m", 1885, 2, 1, None, None),
    (3, "Dario", "Amadeo", "Der Bedenkenträger", "m", 1883, 3, 3, None, 2500000.00),
    (4, "Klaudius", "vom Hafer", "Das Sicherheitspferd", "m", 1919, 4, 3, 3, 12.50),
    (5, "Jensen", "Wang", "Die Lederjacke", "m", 1873, 5, 4, None, 90000000.00),
    (6, "Markus", "Zuckerbäcker", "Der Metaversumskonditor", "m", 1884, 6, 5, None, 60000000.00),
    (7, "Sundar", "Pichler", None, "m", 1882, 7, 6, None, 20000000.00),
    (8, "Ada", "Lochstreifen", "Die Spürnase", "w", 1890, 8, None, None, 3200.00),
    (9, "Grete", "Grammophon", None, "w", 1894, 9, 9, None, 1900.00),
    (10, "Alan", "Turingsfeld", "Der Professor", "m", 1870, 22, None, None, 4000.00),
    (11, "Wilhelm", "Toren", "Der Fenstermacher", "m", 1865, 21, 7, None, 110000000.00),
    (12, "Hugo", "Ecke", "Der Kapitän", "m", 1868, 10, 8, None, 45000.00),
    (13, "Fritz", "Prompt", None, "m", 1904, 11, 1, 2, 85.00),
    (14, "Emil", "Schampus", None, "m", 1899, 12, 8, 12, 140.00),
]

# ------------------------------------------------------------- Nebenfiguren
VORNAMEN_W = ["Hedwig", "Frieda", "Lotte", "Erna", "Mathilde", "Ilse", "Gertrud",
              "Elfriede", "Martha", "Wilhelmine", "Käthe", "Rosa", "Thea", "Henni"]
VORNAMEN_M = ["Otto", "Karl", "Ernst", "Gustav", "Heinrich", "Paul", "Kurt",
              "Walter", "Rudolf", "Bruno", "Egon", "Hans", "Theo", "Willi"]
SILBE_A = ["Kurbel", "Zahn", "Loch", "Röhren", "Dampf", "Kupfer", "Funk", "Schalt",
           "Takt", "Ventil", "Hebel", "Relais", "Spulen", "Nieten", "Zünd", "Öl"]
SILBE_B = ["mann", "berger", "huber", "meier", "stein", "inger", "bauer",
           "hofer", "brecht", "müller", "wald", "schmidt"]
SPITZ = [("Der Zehnfach-Ingenieur", "Die Zehnfach-Ingenieurin"), ("Der Skalierende", "Die Skalierende"),
         ("Der Disruptor", "Die Disruptorin"), None, None, None, None,
         ("Der Hype-Flüsterer", "Die Hype-Flüsterin"), None, ("Der Frühphasen-Fuchs", "Die Frühphasen-Füchsin"),
         None, None]
# Beruf -> (Firma-Auswahl, Vorgesetzter)
ROLLEN = {
    12: ([8], 12), 13: ([8], 12), 17: ([8], 12), 14: ([2], 1),
    16: ([1, 4], None), 15: ([None], None), 18: ([None], None),
    19: ([None], None), 11: ([1, 3, 6], None),
}
CHEF_DER_FIRMA = {1: 2, 3: 3, 4: 5, 6: 7, 2: 1, 8: 12}
ROLLEN_GEWICHT = [12, 12, 12, 13, 13, 17, 17, 17, 14, 14, 16, 16, 15, 15, 15,
                  18, 19, 19, 11, 11]

npcs = []
benutzt = set()
pid = 15
while len(npcs) < 40:
    w = rng.random() < 0.5
    vor = rng.choice(VORNAMEN_W if w else VORNAMEN_M)
    nach = rng.choice(SILBE_A) + rng.choice(SILBE_B)
    if (vor, nach) in benutzt:
        continue
    benutzt.add((vor, nach))
    b = rng.choice(ROLLEN_GEWICHT)
    if b == 17 and not w:
        b = 12
    if b == 14 and not w:
        b = 16
    firmen, chef = ROLLEN[b]
    fid = rng.choice(firmen)
    if chef is None and fid is not None:
        chef = CHEF_DER_FIRMA.get(fid)
    spitz = rng.choice(SPITZ) if b in (15, 19, 11) else None
    if spitz:
        spitz = spitz[1] if w else spitz[0]
    jahr = rng.randint(1870, 1906)
    if b in (12, 13, 17, 14, 16):
        verm = round(rng.uniform(40, 900), 2)
    elif b in (15, 19):
        verm = round(rng.uniform(50000, 900000), 2)
    else:
        verm = round(rng.uniform(100, 5000), 2)
    if rng.random() < 0.12:
        verm = None
    npcs.append((pid, vor, nach, spitz, "w" if w else "m", jahr, b, fid, chef, verm))
    pid += 1
person += npcs

# -------------------------------------------------------------- Maschinen
# MaschineID, Bezeichnung, FirmaID, Baujahr, Zahnraeder, Status
maschine = [
    (1, "ORAKEL-7", 1, 1926, 175000, "defekt"),
    (2, "ORAKEL-6", 1, 1925, 120000, "in Betrieb"),
    (3, "ORAKEL-8", 1, None, None, "angekündigt"),
    (4, "KLAUDE-3", 3, 1926, 130000, "in Betrieb"),
    (5, "GROLL-1", 10, 1926, 9000, "in Betrieb"),
    (6, "ZWILLING-1", 6, 1926, 140000, "in Betrieb"),
    (7, "LAMA-2", 5, 1925, 70000, "in Betrieb"),
    (8, "KOPILOT", 7, 1926, 60000, "in Betrieb"),
    (9, "Rechenkachel H-100", 4, 1925, 800, "in Betrieb"),
    (10, "Robotaxi-Droschke", 2, None, None, "angekündigt"),
    (11, "KLAUDE-2", 3, 1924, 90000, "defekt"),
]

# ------------------------------------------------------------- Luftfahrt
luftschiff = [
    (1, "LZ 127 Hindenbug", 1926, 245, 8),
    (2, "LZ 126 Skalierung", 1925, 213, 8),
    (3, "Starschiff", 1926, 120, 2),
]
# FahrtID, LuftschiffID, Abfahrt, StartStadtID, ZielStadtID
fahrt = [
    (1, 1, "1926-10-01 18:00:00", 3, 4),
    (2, 2, "1926-10-07 09:00:00", 4, 1),
    (3, 1, "1926-10-13 19:00:00", 1, 2),
    (4, 3, "1926-10-14 06:00:00", 2, 1),
    (5, 2, "1926-10-20 12:00:00", 1, 6),
]
# OrtID, Bezeichnung, Deck, LuftschiffID
ort = [
    (1, "Maschinensaal", "B", 1), (2, "Pitch-Salon", "A", 1),
    (3, "Bibliothek", "A", 1), (4, "Bar Skalierungsgesetz", "A", 1),
    (5, "Lichtspielsaal", "A", 1), (6, "Frachtraum und Stall", "C", 1),
    (7, "Funkraum", "B", 1), (8, "Speisesaal", "A", 1),
    (9, "Promenadendeck", "A", 1), (10, "Kapitänsbrücke", "A", 1),
    (11, "Motorgondel", "C", 1), (12, "Startrampe", None, 3),
]

# Passagen (FahrtID, PersonID, Klasse, Kabine)
passage = []
erste = {1: "A01", 2: "A02", 3: "A03", 5: "A04", 6: "A05", 7: "A06", 11: "A07", 10: "B01",
         9: "B02", 8: "B03"}
for p, k in erste.items():
    passage.append((3, p, "Erste" if k.startswith("A") else "Zweite", k))
passage.append((3, 4, "Dritte", "Stall"))
passage.append((3, 13, "Dritte", None))
passage.append((3, 12, "Erste", "Brücke"))
passage.append((3, 14, "Dritte", None))
passage.append((1, 12, "Erste", "Brücke"))
passage.append((1, 11, "Erste", "A01"))
passage.append((1, 10, "Zweite", "B07"))
passage.append((2, 12, "Erste", "Brücke"))
passage.append((2, 5, "Erste", "A02"))
passage.append((2, 9, "Zweite", "B04"))
passage.append((4, 1, "Erste", "Cockpit"))
passage.append((4, 2, "Zweite", "C03"))

an_bord = []
for n in npcs:
    nid, b = n[0], n[6]
    if b in (12, 13, 17):           # Personal der Hindenbug ist immer an Bord
        passage.append((3, nid, "Dritte", None))
        an_bord.append(nid)
    elif rng.random() < 0.6:
        klasse = rng.choice(["Erste", "Zweite", "Zweite", "Dritte"])
        kab = None if klasse == "Dritte" else f"{'AB'[klasse == 'Zweite']}{rng.randint(10, 40)}"
        passage.append((3, nid, klasse, kab))
        an_bord.append(nid)
    else:
        passage.append((rng.choice([1, 2, 4]), nid, rng.choice(["Zweite", "Dritte"]), None))
# doppelte Kabinen vermeiden
seen = set()
for i, (f, p, k, kab) in enumerate(passage):
    if kab and (f, kab) in seen:
        passage[i] = (f, p, k, None)
    elif kab:
        seen.add((f, kab))

# Sichtungen (PersonID, OrtID, Zeitpunkt) am 13.10.1926
T = "1926-10-13 "
sichtung_haupt = [
    (1, 7, "20:50"), (1, 4, "21:05"), (1, 1, "21:14"), (1, 6, "21:38"), (1, 2, "22:10"),
    (2, 8, "20:30"), (2, 2, "21:00"), (2, 2, "21:30"), (2, 2, "21:55"), (2, 1, "22:20"),
    (3, 3, "20:45"), (3, 3, "21:15"), (3, 3, "21:45"), (3, 1, "22:25"),
    (4, 6, "20:00"), (4, 1, "21:16"), (4, 6, "21:40"), (4, 1, "22:30"),
    (5, 4, "21:00"), (5, 4, "21:30"), (5, 4, "22:00"),
    (6, 5, "21:00"), (6, 5, "21:50"),
    (7, 9, "21:10"), (7, 8, "21:45"),
    (8, 1, "22:35"), (9, 2, "21:20"), (9, 1, "22:40"),
    (10, 3, "21:00"), (10, 1, "22:45"),
    (11, 3, "21:05"), (11, 8, "22:00"),
    (12, 10, "19:00"), (12, 10, "21:00"), (12, 10, "23:00"),
    (13, 1, "21:02"), (13, 8, "21:25"),
    (14, 1, "21:12"), (14, 4, "21:33"),
]
sichtung = [(p, o, T + z + ":00") for p, o, z in sichtung_haupt]
for nid in an_bord:
    for _ in range(rng.randint(1, 3)):
        o = rng.choice([2, 3, 4, 5, 7, 8, 9, 11, 4, 8, 9])
        h = rng.choice([19, 20, 21, 22, 23])
        m = rng.randint(0, 59)
        sichtung.append((nid, o, f"{T}{h:02d}:{m:02d}:00"))
sichtung.sort(key=lambda s: s[2])
sichtung = [(i + 1,) + s for i, s in enumerate(sichtung)]

# Beweisstücke
# BeweisID, Bezeichnung, FundortID, Fundzeit, Gewicht_g, BesitzerID
beweis = [
    (1, "Gestanzte Lochkarte mit einem X", 1, "1926-10-13 22:36:00", 3, 1),
    (2, "Haferkrümel", 1, "1926-10-13 22:37:00", 1, 4),
    (3, "Leeres Champagnerglas", 1, "1926-10-13 22:38:00", 180, 14),
    (4, "Notizzettel: Bitte sei hilfreich", 1, "1926-10-13 22:39:00", 2, 13),
    (5, "Manuskript: Über die Gefahren, Band 7", 3, "1926-10-13 22:50:00", 2400, 3),
    (6, "Lederjackenknopf", 4, "1926-10-13 23:00:00", 4, 5),
    (7, "Prospekt: Zum Mars bis 1928", 9, "1926-10-13 23:10:00", 50, None),
    (8, "Unbekannter Handschuh", 7, "1926-10-13 23:20:00", 60, None),
    (9, "Goldene Rechenwalze", 6, "1926-10-14 03:20:00", 12000, 2),
    (10, "Kiste mit Aufschrift GROLL", 6, "1926-10-14 03:21:00", None, 1),
]

# Telegramme: TelegrammID, AbsenderID, EmpfaengerID, Gesendet, Text, Kosten
telegramm = [
    (1, 1, 1, "1926-01-01 00:01:00", "ERINNERUNG STOP ROBOTAXI NAECHSTES JAHR STOP", 1.10),
    (2, 1, 2, "1926-10-10 08:00:00", "SIE SIND NICHT OFFEN STOP ICH VERKLAGE SIE STOP", 2.40),
    (3, 2, 1, "1926-10-10 08:05:00", "BITTE NICHT STOP BIETE 9,74 MARK FUER IHR TELEGRAPHENNETZ STOP", 3.30),
    (4, 3, 2, "1926-10-11 09:30:00", "BITTE LANGSAMER STOP HABE 300 SEITEN BEDENKEN STOP", 5.00),
    (5, 2, 9, "1926-10-12 10:00:00", "EXKLUSIV STOP ORAKEL-8 KOMMT BALD STOP DEFINIERE BALD SPAETER STOP", 3.10),
    (6, 6, 7, "1926-10-12 15:00:00", "BESUCHEN SIE MEIN METAVERSUM STOP SONST KOMMT NIEMAND STOP", 2.90),
    (7, 7, 6, "1926-10-12 15:30:00", "NEIN STOP", 0.40),
    (8, 11, 2, "1926-10-12 17:00:00", "SCHECK ANBEI STOP BITTE KOPILOT ERWAEHNEN STOP", 2.20),
    (9, 1, 5, "1926-10-13 20:52:00", "WALZE HEUTE NACHT STOP GROLL WIRD GROESSER ALS ORAKEL STOP", 4.20),
    (10, 5, 1, "1926-10-13 21:01:00", "KACHELN LIEFERBAR STOP NUR GEGEN VORKASSE STOP", 2.80),
    (11, 14, 1, "1926-10-13 21:35:00", "SAAL FREI STOP", 0.80),
    (12, 9, 8, "1926-10-13 23:05:00", "TIPP STOP DAS PFERD WEISS ETWAS STOP", 1.60),
    (13, 2, 2, "1926-10-14 00:30:00", "NOTIZ AN MICH STOP NICHT PANISCH WIRKEN STOP", 1.20),
]
# ein paar Telegramme der Nebenfiguren
telegrafistinnen = [n[0] for n in npcs if n[6] == 14]
tid = len(telegramm) + 1
for nid in [n[0] for n in npcs][:12]:
    empf = rng.choice([1, 2, 3, 5, 6])
    text = rng.choice(["ERBITTE INVESTITION STOP", "HABE IDEE FUER DENKMASCHINE STOP",
                       "KAUFE ALLES STOP", "IST ES SCHON AGI STOP", "BITTE UM AUTOGRAMM STOP"])
    telegramm.append((tid, nid, empf, f"1926-10-{rng.randint(2, 12):02d} {rng.randint(8, 18):02d}:00:00",
                      text, round(rng.uniform(0.5, 2.5), 2)))
    tid += 1

# Zahlungen: ZahlungID, ZahlerID, EmpfaengerID, Betrag, Datum, Zweck
zahlung = [
    (1, 11, 2, 10000000.00, "1926-09-01", "Strategische Partnerschaft"),
    (2, 2, 5, 4000000.00, "1926-09-15", "Rechenkacheln"),
    (3, 6, 5, 3500000.00, "1926-09-20", "Rechenkacheln"),
    (4, 7, 5, 3000000.00, "1926-09-22", "Rechenkacheln"),
    (5, 3, 5, 1500000.00, "1926-09-25", "Rechenkacheln"),
    (6, 3, 4, 12.50, "1926-10-01", "Hafer"),
    (7, 2, 13, 85.00, "1926-10-01", "Praktikum (Bezahlung in Erfahrung)"),
    (8, 1, 5, 2500000.00, "1926-10-13", "Rechenkacheln (dringend)"),
    (9, 1, 14, 500.00, "1926-10-13", "Champagner und Schweigen"),
    (10, 1, 9, 1000.00, "1926-10-14", "Wohlwollende Berichterstattung"),
]
zid = len(zahlung) + 1
vcs = [n[0] for n in npcs if n[6] in (15, 19)]
for nid in vcs:
    for _ in range(rng.randint(1, 2)):
        empf = rng.choice([2, 3, 6, 7, 1])
        zahlung.append((zid, nid, empf, round(rng.uniform(5000, 80000), 2),
                        f"1926-{rng.randint(6, 10):02d}-{rng.randint(1, 28):02d}", "Frühphasen-Investition"))
        zid += 1

# Aussagen: AussageID, ZeugeID, BetrifftID, Zeitpunkt, Inhalt, Glaubwuerdigkeit
aussage = [
    (1, 4, 1, "1926-10-13 23:30:00", "Herr Moschus bat mich, eine goldene Walze zu tragen. Das konnte ich leider nicht verantworten.", 10),
    (2, 1, 2, "1926-10-13 23:35:00", "Altmann hat die Walze selbst versteckt. Für die Presse.", 2),
    (3, 2, 1, "1926-10-13 23:40:00", "Ich würde nie schlecht über Herrn Moschus reden. Aber er war es.", 6),
    (4, 5, 1, "1926-10-13 23:45:00", "Ich verkaufe an alle. Auch an Diebe. Besonders an Diebe.", 7),
    (5, 14, 1, "1926-10-13 23:50:00", "Ich habe nichts gesehen. Für 500 Mark sehe ich grundsätzlich nichts.", 4),
    (6, 3, 1, "1926-10-13 23:55:00", "Genau dieses Szenario steht auf Seite 212 meines Berichts.", 8),
    (7, 13, 2, "1926-10-14 00:05:00", "Ich habe der Maschine nur gesagt, sie soll sich Mühe geben.", 5),
    (8, 6, 7, "1926-10-14 00:10:00", "Pichler war es. Oder jemand im Metaversum. Kommt jemand ins Metaversum?", 1),
    (9, 9, 4, "1926-10-14 00:15:00", "Das Pferd war um 21:16 im Maschinensaal. Es wirkte besorgt.", 9),
    (10, 10, 1, "1926-10-14 00:20:00", "Die Lochkarte stammt eindeutig aus einer Moschus-Stanzmaschine.", 9),
    (11, 7, 6, "1926-10-14 00:25:00", "Ich habe Herrn Zuckerbäcker schon vor Ihnen indiziert.", 3),
    (12, 11, 2, "1926-10-14 00:30:00", "Altmann? Den habe ich bezahlt. Der war beschäftigt.", 5),
]
aid = len(aussage) + 1
for nid in rng.sample(an_bord, 6):
    betr = rng.choice([1, 2, 5, 6, 7, 13])
    txt = rng.choice(["Ich habe jemanden mit Lederjacke gesehen.", "Es roch nach Rakete.",
                      "Ich war beim Lichtspiel, da war sonst niemand.", "Ich weiß nichts, aber ich habe eine Meinung.",
                      "Die Person sprach ständig von Skalierung."])
    aussage.append((aid, nid, betr, f"1926-10-14 0{rng.randint(0, 2)}:{rng.randint(0, 59):02d}:00", txt,
                    rng.randint(1, 6)))
    aid += 1

# ------------------------------------------------------------------ SQL-Text
DDL = """-- =====================================================================
--  DER FALL ORAKEL-7  ·  Übungsdatenbank für MariaDB (3. Normalform)
--  Detektei Null & Nichtig, Neu-Palo, Oktober 1926
--  Erzeugt von werkzeuge/build_sql.py (Seed 1926). Nicht von Hand ändern,
--  sonst stimmen die Lösungsbuchstaben im Regelbuch nicht mehr.
-- =====================================================================

SET NAMES utf8mb4;
DROP DATABASE IF EXISTS detektei;
CREATE DATABASE detektei CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE detektei;

CREATE TABLE stadt (
  StadtID   TINYINT UNSIGNED NOT NULL,
  Name      VARCHAR(40) NOT NULL,
  Land      VARCHAR(40) NOT NULL,
  PRIMARY KEY (StadtID)
);

CREATE TABLE beruf (
  BerufID     TINYINT UNSIGNED NOT NULL,
  Bezeichnung VARCHAR(40) NOT NULL,
  PRIMARY KEY (BerufID)
);

CREATE TABLE firma (
  FirmaID        TINYINT UNSIGNED NOT NULL,
  Firmenname     VARCHAR(60) NOT NULL,
  Branche        VARCHAR(40) NOT NULL,
  Gruendungsjahr YEAR NOT NULL,
  StadtID        TINYINT UNSIGNED NOT NULL,
  GruenderID     SMALLINT UNSIGNED NOT NULL,
  LeiterID       SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (FirmaID),
  FOREIGN KEY (StadtID) REFERENCES stadt(StadtID)
);

CREATE TABLE person (
  PersonID       SMALLINT UNSIGNED NOT NULL,
  Vorname        VARCHAR(30) NOT NULL,
  Nachname       VARCHAR(30) NOT NULL,
  Spitzname      VARCHAR(40) NULL,
  Geschlecht     ENUM('w','m','d') NOT NULL,
  Geburtsjahr    SMALLINT UNSIGNED NOT NULL,
  BerufID        TINYINT UNSIGNED NOT NULL,
  FirmaID        TINYINT UNSIGNED NULL,
  VorgesetzterID SMALLINT UNSIGNED NULL,
  Vermoegen      DECIMAL(12,2) NULL,
  PRIMARY KEY (PersonID),
  FOREIGN KEY (BerufID) REFERENCES beruf(BerufID),
  FOREIGN KEY (FirmaID) REFERENCES firma(FirmaID),
  FOREIGN KEY (VorgesetzterID) REFERENCES person(PersonID)
);

CREATE TABLE maschine (
  MaschineID  TINYINT UNSIGNED NOT NULL,
  Bezeichnung VARCHAR(40) NOT NULL,
  FirmaID     TINYINT UNSIGNED NOT NULL,
  Baujahr     YEAR NULL,
  Zahnraeder  INT UNSIGNED NULL,
  Status      ENUM('in Betrieb','defekt','verschwunden','angekündigt') NOT NULL,
  PRIMARY KEY (MaschineID),
  FOREIGN KEY (FirmaID) REFERENCES firma(FirmaID)
);

CREATE TABLE luftschiff (
  LuftschiffID TINYINT UNSIGNED NOT NULL,
  Name         VARCHAR(40) NOT NULL,
  Baujahr      YEAR NOT NULL,
  Laenge_m     SMALLINT UNSIGNED NOT NULL,
  HerstellerID TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (LuftschiffID),
  FOREIGN KEY (HerstellerID) REFERENCES firma(FirmaID)
);

CREATE TABLE fahrt (
  FahrtID      TINYINT UNSIGNED NOT NULL,
  LuftschiffID TINYINT UNSIGNED NOT NULL,
  Abfahrt      DATETIME NOT NULL,
  StartStadtID TINYINT UNSIGNED NOT NULL,
  ZielStadtID  TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (FahrtID),
  FOREIGN KEY (LuftschiffID) REFERENCES luftschiff(LuftschiffID),
  FOREIGN KEY (StartStadtID) REFERENCES stadt(StadtID),
  FOREIGN KEY (ZielStadtID)  REFERENCES stadt(StadtID)
);

CREATE TABLE passage (
  FahrtID  TINYINT UNSIGNED NOT NULL,
  PersonID SMALLINT UNSIGNED NOT NULL,
  Klasse   ENUM('Erste','Zweite','Dritte') NOT NULL,
  Kabine   VARCHAR(8) NULL,
  PRIMARY KEY (FahrtID, PersonID),
  FOREIGN KEY (FahrtID)  REFERENCES fahrt(FahrtID),
  FOREIGN KEY (PersonID) REFERENCES person(PersonID)
);

CREATE TABLE ort (
  OrtID        TINYINT UNSIGNED NOT NULL,
  Bezeichnung  VARCHAR(40) NOT NULL,
  Deck         CHAR(1) NULL,
  LuftschiffID TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (OrtID),
  FOREIGN KEY (LuftschiffID) REFERENCES luftschiff(LuftschiffID)
);

CREATE TABLE sichtung (
  SichtungID SMALLINT UNSIGNED NOT NULL,
  PersonID   SMALLINT UNSIGNED NOT NULL,
  OrtID      TINYINT UNSIGNED NOT NULL,
  Zeitpunkt  DATETIME NOT NULL,
  PRIMARY KEY (SichtungID),
  FOREIGN KEY (PersonID) REFERENCES person(PersonID),
  FOREIGN KEY (OrtID)    REFERENCES ort(OrtID)
);

CREATE TABLE beweisstueck (
  BeweisID    TINYINT UNSIGNED NOT NULL,
  Bezeichnung VARCHAR(60) NOT NULL,
  FundortID   TINYINT UNSIGNED NOT NULL,
  Fundzeit    DATETIME NOT NULL,
  Gewicht_g   INT UNSIGNED NULL,
  BesitzerID  SMALLINT UNSIGNED NULL,
  PRIMARY KEY (BeweisID),
  FOREIGN KEY (FundortID)  REFERENCES ort(OrtID),
  FOREIGN KEY (BesitzerID) REFERENCES person(PersonID)
);

CREATE TABLE telegramm (
  TelegrammID  SMALLINT UNSIGNED NOT NULL,
  AbsenderID   SMALLINT UNSIGNED NOT NULL,
  EmpfaengerID SMALLINT UNSIGNED NOT NULL,
  Gesendet     DATETIME NOT NULL,
  Text         VARCHAR(255) NOT NULL,
  Kosten       DECIMAL(5,2) NOT NULL,
  PRIMARY KEY (TelegrammID),
  FOREIGN KEY (AbsenderID)   REFERENCES person(PersonID),
  FOREIGN KEY (EmpfaengerID) REFERENCES person(PersonID)
);

CREATE TABLE zahlung (
  ZahlungID    SMALLINT UNSIGNED NOT NULL,
  ZahlerID     SMALLINT UNSIGNED NOT NULL,
  EmpfaengerID SMALLINT UNSIGNED NOT NULL,
  Betrag       DECIMAL(12,2) NOT NULL,
  Datum        DATE NOT NULL,
  Zweck        VARCHAR(80) NOT NULL,
  PRIMARY KEY (ZahlungID),
  FOREIGN KEY (ZahlerID)     REFERENCES person(PersonID),
  FOREIGN KEY (EmpfaengerID) REFERENCES person(PersonID)
);

CREATE TABLE aussage (
  AussageID         SMALLINT UNSIGNED NOT NULL,
  ZeugeID           SMALLINT UNSIGNED NOT NULL,
  BetrifftID        SMALLINT UNSIGNED NOT NULL,
  Zeitpunkt         DATETIME NOT NULL,
  Inhalt            VARCHAR(255) NOT NULL,
  Glaubwuerdigkeit  TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (AussageID),
  FOREIGN KEY (ZeugeID)    REFERENCES person(PersonID),
  FOREIGN KEY (BetrifftID) REFERENCES person(PersonID),
  CONSTRAINT chk_glaubwuerdigkeit CHECK (Glaubwuerdigkeit BETWEEN 1 AND 10)
);
"""

parts = [DDL, "-- ------------------------------------------------------------ Daten"]
parts.append(insert("stadt", ["StadtID", "Name", "Land"], stadt))
parts.append(insert("beruf", ["BerufID", "Bezeichnung"], beruf))
parts.append("-- Firmen zuerst ohne Fremdschlüssel auf person (Henne-Ei-Problem),\n"
             "-- die Schlüssel werden unten per ALTER TABLE ergänzt.")
parts.append(insert("firma", ["FirmaID", "Firmenname", "Branche", "Gruendungsjahr", "StadtID",
                              "GruenderID", "LeiterID"], firma))
# Personen: Vorgesetzte müssen vor Untergebenen stehen -> sortieren nach Abhängigkeit
person_sorted = sorted(person, key=lambda p: (p[8] is not None, p[0]))
parts.append("-- Hauptfiguren (1-14) und prozedural erzeugte Nebenfiguren (ab 15)")
parts.append(insert("person", ["PersonID", "Vorname", "Nachname", "Spitzname", "Geschlecht",
                               "Geburtsjahr", "BerufID", "FirmaID", "VorgesetzterID", "Vermoegen"],
                    person_sorted))
parts.append("ALTER TABLE firma\n  ADD FOREIGN KEY (GruenderID) REFERENCES person(PersonID),\n"
             "  ADD FOREIGN KEY (LeiterID)   REFERENCES person(PersonID);")
parts.append(insert("maschine", ["MaschineID", "Bezeichnung", "FirmaID", "Baujahr", "Zahnraeder", "Status"], maschine))
parts.append(insert("luftschiff", ["LuftschiffID", "Name", "Baujahr", "Laenge_m", "HerstellerID"], luftschiff))
parts.append(insert("fahrt", ["FahrtID", "LuftschiffID", "Abfahrt", "StartStadtID", "ZielStadtID"], fahrt))
parts.append(insert("passage", ["FahrtID", "PersonID", "Klasse", "Kabine"], sorted(passage)))
parts.append(insert("ort", ["OrtID", "Bezeichnung", "Deck", "LuftschiffID"], ort))
parts.append(insert("sichtung", ["SichtungID", "PersonID", "OrtID", "Zeitpunkt"], sichtung))
parts.append(insert("beweisstueck", ["BeweisID", "Bezeichnung", "FundortID", "Fundzeit", "Gewicht_g", "BesitzerID"], beweis))
parts.append(insert("telegramm", ["TelegrammID", "AbsenderID", "EmpfaengerID", "Gesendet", "Text", "Kosten"], telegramm))
parts.append(insert("zahlung", ["ZahlungID", "ZahlerID", "EmpfaengerID", "Betrag", "Datum", "Zweck"], zahlung))
parts.append(insert("aussage", ["AussageID", "ZeugeID", "BetrifftID", "Zeitpunkt", "Inhalt", "Glaubwuerdigkeit"], aussage))
parts.append("""-- Ein eigener Benutzer für die Ermittlungen (DCL)
CREATE USER IF NOT EXISTS 'ermittler'@'%' IDENTIFIED BY 'lupe1926';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE VIEW, SHOW VIEW ON detektei.* TO 'ermittler'@'%';
FLUSH PRIVILEGES;
""")

out = ROOT / "sql" / "detektei_orakel.sql"
out.write_text("\n\n".join(parts) + "\n", encoding="utf-8")
beruf_name = dict(beruf)
(ROOT / "werkzeuge" / "npcs.json").write_text(json.dumps(
    [{"id": n[0], "name": f"{n[1]} {n[2]}", "beruf": beruf_name[n[6]], "spitz": n[3], "geschlecht": n[4]} for n in npcs],
    ensure_ascii=False, indent=1), encoding="utf-8")
print("geschrieben:", out, "Personen:", len(person), "Sichtungen:", len(sichtung))
