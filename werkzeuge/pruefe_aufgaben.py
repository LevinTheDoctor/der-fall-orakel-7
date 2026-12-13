#!/usr/bin/env python3
"""Prüft alle Aufgaben gegen die laufende MariaDB und schreibt aufgaben.json für Typst.

Aufruf:  python3 werkzeuge/pruefe_aufgaben.py [docker|podman]
"""
import importlib.util, json, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("aufgaben", HERE / "aufgaben.py")
m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
ENGINE = sys.argv[1] if len(sys.argv) > 1 else "docker"


def run(sql):
    r = subprocess.run([ENGINE, "exec", "-i", "detektei-orakel7", "mariadb", "-uroot", "-porakel1926",
                        "--batch", "--default-character-set=utf8mb4", "detektei"],
                       input=sql, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"SQL-Fehler:\n{sql}\n{r.stderr}")
    lines = [l for l in r.stdout.rstrip("\n").split("\n") if l != ""]
    rows = [l.split("\t") for l in lines]
    return (rows[0], rows[1:]) if rows else ([], [])


# Kreuzworträtsel-Felder in Lesereihenfolge nummerieren
zellen = {}
for wort, r, c, d, _ in m.KREUZWORT:
    for i, ch in enumerate(wort):
        p = (r, c + i) if d == "H" else (r + i, c)
        if p in zellen and zellen[p] != ch:
            raise SystemExit(f"Kreuzung passt nicht bei {p}")
        zellen[p] = ch
reihenfolge = sorted(zellen)
feldnr = {p: i + 1 for i, p in enumerate(reihenfolge)}
feld_buchstabe = {feldnr[p]: zellen[p] for p in reihenfolge}

fehler = 0
belegt = {}
out = {"stationen": [], "epilog": [], "kreuzwort": {
    "woerter": [dict(wort=w, zeile=r, spalte=c, richtung=d, hinweis=h) for w, r, c, d, h in m.KREUZWORT],
    "felder": [dict(nr=feldnr[p], zeile=p[0], spalte=p[1]) for p in reihenfolge]}}
for st in m.STATIONEN:
    s_out = {k: v for k, v in st.items() if k != "aufgaben"}
    s_out["aufgaben"] = []
    for a in st["aufgaben"]:
        kopf, zeilen = run(a["sql"])
        z, sp, art = a["regel"]
        if z == "anzahl":
            wert = str(len(zeilen))
        else:
            wert = zeilen[z][sp]
        if art == "zahl":
            n = int(float(wert))
            buchstabe = chr(ord("A") + n - 1) if 1 <= n <= 26 else "?"
        else:
            buchstabe = wert.strip()[0].upper()
        soll = feld_buchstabe[a["feld"]]
        ok = buchstabe == soll
        fehler += not ok
        if a["feld"] in belegt:
            print(f"!! Feld {a['feld']} doppelt: {belegt[a['feld']]} und {a['id']}"); fehler += 1
        belegt[a["feld"]] = a["id"]
        print(f"{'OK ' if ok else 'XX '} {a['id']:>4}  Feld {a['feld']:>2}  Wert {wert!r:28} -> {buchstabe}  (soll {soll})")
        a_out = dict(a, regel=list(a["regel"]), kopf=kopf, zeilen=zeilen[:12], zeilen_gesamt=len(zeilen),
                     wert=wert, buchstabe=buchstabe)
        s_out["aufgaben"].append(a_out)
    out["stationen"].append(s_out)

# Kapitel Zwei: Buchstabe muss zur Position im Lösungswort passen
out["kapitel2"] = {"loesungswort": m.LOESUNGSWORT_K2, "stationen": []}
for st in m.KAPITEL2:
    s_out = {k: v for k, v in st.items() if k != "aufgaben"}
    s_out["aufgaben"] = []
    for a in st["aufgaben"]:
        kopf, zeilen = run(a["sql"])
        z, sp, art = a["regel"]
        wert = str(len(zeilen)) if z == "anzahl" else zeilen[z][sp]
        buchstabe = chr(64 + int(float(wert))) if art == "zahl" else wert.strip()[0].upper()
        soll = m.LOESUNGSWORT_K2[a["feld"] - 1]
        fehler += buchstabe != soll
        print(f"{'OK ' if buchstabe == soll else 'XX '} {a['id']:>4}  Pos {a['feld']}  Wert {wert!r:28} -> {buchstabe}  (soll {soll})")
        s_out["aufgaben"].append(dict(a, regel=list(a["regel"]), kopf=kopf, zeilen=zeilen[:12],
                                      zeilen_gesamt=len(zeilen), wert=wert, buchstabe=buchstabe))
    out["kapitel2"]["stationen"].append(s_out)

fehlend = sorted(set(feld_buchstabe) - set(belegt))
if fehlend:
    print("!! Felder ohne Aufgabe:", fehlend); fehler += 1

# Epilog in einer Transaktion testen und zurückrollen (View wird danach entfernt)
for e in m.EPILOG:
    sql = e["sql"].replace("COMMIT;", "ROLLBACK;")
    if e["id"] == "E.2":
        sql = "START TRANSACTION;\n" + sql + "\nROLLBACK;"
    if e["id"] == "E.3":
        sql += "\nDROP VIEW akte_maschinensaal;"
    run(sql)
    print(f"OK  {e['id']:>4}  läuft fehlerfrei (zurückgerollt)")
    out["epilog"].append(e)

(HERE / "aufgaben.json").write_text(json.dumps(out, ensure_ascii=False, indent=1), encoding="utf-8")
print("\nFehler:", fehler)
sys.exit(1 if fehler else 0)
