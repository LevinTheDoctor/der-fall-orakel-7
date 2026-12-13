# Der Fall ORAKEL-7

**Ein SQL-Detektivspiel im Stil eines Pen-and-Paper-Regelbuchs aus den 1920ern, zum Üben für Datenbank-Klausuren (MariaDB, dritte Normalform).**

Neu-Palo, 13. Oktober 1926. An Bord des Luftschiffs *LZ 127 Hindenbug* verschwindet die Goldene Rechenwalze aus der Denkmaschine ORAKEL-7 der „Offenes Orakel AG“, die trotz ihres Namens niemandem verrät, wie ihre Maschine funktioniert. Verdächtig sind ein Raketenbaron, ein Visionär im Rollkragen, ein Bedenkenträger mit seinem Sicherheitspferd, ein Rechenkachel-Händler in Lederjacke und ein halber Zeppelin voller prozedural erzeugter Fahrgäste.

Du ermittelst mit SQL. Jede gelöste Aufgabe liefert einen Buchstaben für ein Kreuzworträtsel, und das Rätsel löst den Fall.

![Hauptfiguren](bilder/figuren_hauptrollen.png)

## Was drin ist

- **[`regelbuch.pdf`](regelbuch.pdf)**: 56 Seiten im gealterten Art-déco-Stil mit 102 ausfüllbaren PDF-Feldern
  - Prolog, Spielregeln, Charakterbögen mit Pixel-Figuren und Spielwerten (Hype, Kapital, Bedenken, Ehrlichkeit)
  - 40 prozedural erzeugte Nebenfiguren, deren Namen, Berufe und Aussehen aus einem Seed entstehen
  - 9 Stationen mit 31 Aufgaben, jeweils mit Best Practices und einem Abschnitt „Was du gelernt hast“
  - Epilog mit INSERT, UPDATE, Transaktionen, View und GRANT
  - Kreuzworträtsel mit Anklageschrift, Lösungen mit erwarteten Result Sets, Auflösung der Geschichte
  - Docker-Anleitung und der vollständige Code von `docker-compose.yml` und SQL-Skript
- **[`kapitel2.pdf`](kapitel2.pdf)**: Kapitel Zwei „Die Kacheln von Austin“, 9 Seiten mit 7 Zusatzaufgaben zu den typischen Schwachstellen: Result Sets richtig ablesen, was `COUNT` bei NULL zählt, `GROUP BY` nach einem `LEFT JOIN` und `HAVING`. Lösungswort mit 7 Buchstaben.
- **[`sql/detektei_orakel.sql`](sql/detektei_orakel.sql)**: Datenbank `detektei` mit 13 Tabellen in 3NF (Self-Join, zwei Fremdschlüssel auf dieselbe Tabelle, zusammengesetzter Primärschlüssel, ENUM, YEAR, CHECK, NULL-Fallen)
- **[`docker-compose.yml`](docker-compose.yml)**: MariaDB 11.4, lädt das Skript beim ersten Start
- **[`werkzeuge/`](werkzeuge/)**: Generatoren und ein Prüfskript, das alle Lösungen gegen die Datenbank ausführt

| Station | Thema |
|---|---|
| I · Der erste Blick | SELECT, FROM, WHERE |
| II · Spuren im Staub | LIKE, IN, BETWEEN, IS NULL |
| III · Ordnung im Chaos | ORDER BY, DISTINCT, LIMIT, Alias |
| IV · Zählen, Rechnen, Schweigen | Aggregatfunktionen |
| V · Die Gruppenbildung | GROUP BY, HAVING |
| VI · Verbindungen knüpfen | INNER JOIN über mehrere Tabellen |
| VII · Was fehlt, verrät am meisten | LEFT/RIGHT JOIN, Self-Join |
| VIII · Fragen hinter Fragen | Unterabfragen, IN, NOT EXISTS |
| IX · Die Uhr lügt nicht | Datums- und Zeitfunktionen |

## Einblicke

| | | |
|---|---|---|
| ![Titel](bilder/seite_titel.png) | ![Prolog](bilder/seite_prolog.png) | ![Figuren](bilder/seite_figuren.png) |
| ![Fahrgäste](bilder/seite_fahrgaeste.png) | ![Bordkartei](bilder/seite_bordkartei.png) | ![Station](bilder/seite_station.png) |
| ![Kreuzworträtsel](bilder/seite_kreuzwort.png) | ![Lösungen](bilder/seite_loesungen.png) | ![Fahrgäste als Pixel](bilder/figuren_fahrgaeste.png) |

## Schnellstart

Voraussetzung: Docker mit Compose-Plugin (`docker compose version`).

```bash
git clone https://github.com/LevinTheDoctor/der-fall-orakel-7.git
cd der-fall-orakel-7
docker compose up -d
docker exec -it detektei-orakel7 mariadb -u ermittler -plupe1926 detektei
```

Grafische Clients (HeidiSQL, DBeaver …): Host `127.0.0.1`, Port **3307**, Benutzer `ermittler` / `lupe1926`, Datenbank `detektei`.

Zurücksetzen: `docker compose down -v`, danach erneut `docker compose up -d`.

Die Zugangsdaten sind absichtlich einfach gehalten: Die Datenbank ist nur zum lokalen Üben gedacht.

## Selbst bauen

```bash
python3 werkzeuge/build_sql.py                 # SQL-Skript + Nebenfiguren (Seed 1926)
python3 werkzeuge/sprites.py                   # Pixel-Figuren
docker compose down -v && docker compose up -d
python3 werkzeuge/pruefe_aufgaben.py docker    # prüft alle 31 Buchstaben, schreibt aufgaben.json
pip install pymupdf pillow
python3 werkzeuge/formularfelder.py            # kompiliert regelbuch.typ und kapitel2.typ (Typst), setzt die Eingabefelder
python3 werkzeuge/bilder.py                    # Vorschaubilder
```

Gemeinsames Layout liegt in `stil.typ`. Das Regelbuch wird mit [Typst](https://typst.app) gesetzt und nutzt die macOS-Schriften Didot, Futura, Baskerville, Courier New und American Typewriter.

## Hinweis

Eine satirische, frei erfundene Geschichte. Ähnlichkeiten mit real existierenden Tech-Unternehmern sind Parodie; alle Figuren, Firmen und Ereignisse sind fiktiv.
