-- =====================================================================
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


-- ------------------------------------------------------------ Daten

INSERT INTO stadt (StadtID, Name, Land) VALUES
  (1, 'Neu-Palo', 'USA'),
  (2, 'Austin', 'USA'),
  (3, 'Friedrichshafen', 'Deutschland'),
  (4, 'Lakehurst', 'USA'),
  (5, 'Redmund', 'USA'),
  (6, 'Berlin', 'Deutschland'),
  (7, 'Wien', 'Österreich');

INSERT INTO beruf (BerufID, Bezeichnung) VALUES
  (1, 'Industrieller'),
  (2, 'Visionär'),
  (3, 'Sicherheitsphilosoph'),
  (4, 'Sicherheitspferd'),
  (5, 'Rechenkachel-Fabrikant'),
  (6, 'Lichtspiel-Magnat'),
  (7, 'Auskunftei-Direktor'),
  (8, 'Inspektorin'),
  (9, 'Journalistin'),
  (10, 'Kapitän'),
  (11, 'Prompt-Flüsterer'),
  (12, 'Kellner'),
  (13, 'Maschinist'),
  (14, 'Telegrafistin'),
  (15, 'Risikokapitalgeber'),
  (16, 'Lochkartenstanzer'),
  (17, 'Stewardess'),
  (18, 'Zigarrenverkäufer'),
  (19, 'Börsenmakler'),
  (20, 'Hellseherin'),
  (21, 'Fensterfabrikant'),
  (22, 'Gutachter');

-- Firmen zuerst ohne Fremdschlüssel auf person (Henne-Ei-Problem),
-- die Schlüssel werden unten per ALTER TABLE ergänzt.

INSERT INTO firma (FirmaID, Firmenname, Branche, Gruendungsjahr, StadtID, GruenderID, LeiterID) VALUES
  (1, 'Offenes Orakel AG', 'Denkmaschinen', 1915, 1, 1, 2),
  (2, 'Moschus Raketen & Telegraphen', 'Raketen', 1922, 2, 1, 1),
  (3, 'Anthropos & Söhne', 'Denkmaschinen', 1921, 1, 3, 3),
  (4, 'Wang Rechenkacheln KG', 'Rechenkacheln', 1913, 1, 5, 5),
  (5, 'Metaversum-Lichtspiele', 'Lichtspiele', 1924, 1, 6, 6),
  (6, 'Gugel Auskunftei', 'Auskunft', 1918, 1, 7, 7),
  (7, 'Fenster & Toren GmbH', 'Fenster', 1905, 5, 11, 11),
  (8, 'Luftschiffbau Ecke', 'Luftfahrt', 1908, 3, 12, 12),
  (9, 'Die Tägliche Lochkarte', 'Presse', 1920, 6, 9, 9),
  (10, 'Groll-Werke', 'Denkmaschinen', 1926, 2, 1, 1);

-- Hauptfiguren (1-14) und prozedural erzeugte Nebenfiguren (ab 15)

INSERT INTO person (PersonID, Vorname, Nachname, Spitzname, Geschlecht, Geburtsjahr, BerufID, FirmaID, VorgesetzterID, Vermoegen) VALUES
  (1, 'Elon', 'Moschus', 'Der Raketenbaron', 'm', 1881, 1, 2, NULL, 250000000.0),
  (2, 'Samuel', 'Altmann', 'Sam', 'm', 1885, 2, 1, NULL, NULL),
  (3, 'Dario', 'Amadeo', 'Der Bedenkenträger', 'm', 1883, 3, 3, NULL, 2500000.0),
  (5, 'Jensen', 'Wang', 'Die Lederjacke', 'm', 1873, 5, 4, NULL, 90000000.0),
  (6, 'Markus', 'Zuckerbäcker', 'Der Metaversumskonditor', 'm', 1884, 6, 5, NULL, 60000000.0),
  (7, 'Sundar', 'Pichler', NULL, 'm', 1882, 7, 6, NULL, 20000000.0),
  (8, 'Ada', 'Lochstreifen', 'Die Spürnase', 'w', 1890, 8, NULL, NULL, 3200.0),
  (9, 'Grete', 'Grammophon', NULL, 'w', 1894, 9, 9, NULL, 1900.0),
  (10, 'Alan', 'Turingsfeld', 'Der Professor', 'm', 1870, 22, NULL, NULL, 4000.0),
  (11, 'Wilhelm', 'Toren', 'Der Fenstermacher', 'm', 1865, 21, 7, NULL, 110000000.0),
  (12, 'Hugo', 'Ecke', 'Der Kapitän', 'm', 1868, 10, 8, NULL, 45000.0),
  (17, 'Henni', 'Zündhofer', NULL, 'w', 1895, 19, NULL, NULL, 428013.76),
  (22, 'Kurt', 'Kurbelstein', 'Der Hype-Flüsterer', 'm', 1904, 19, NULL, NULL, 588240.46),
  (26, 'Otto', 'Kupferwald', NULL, 'm', 1902, 18, NULL, NULL, NULL),
  (28, 'Henni', 'Kurbelberger', NULL, 'w', 1872, 19, NULL, NULL, 670398.21),
  (30, 'Theo', 'Zahnberger', 'Der Skalierende', 'm', 1882, 19, NULL, NULL, 158835.49),
  (32, 'Karl', 'Zahnbauer', NULL, 'm', 1892, 15, NULL, NULL, 68353.38),
  (35, 'Bruno', 'Hebelwald', NULL, 'm', 1893, 18, NULL, NULL, 1761.11),
  (36, 'Paul', 'Kupfermeier', NULL, 'm', 1875, 19, NULL, NULL, 466421.94),
  (46, 'Karl', 'Zahnhofer', NULL, 'm', 1902, 18, NULL, NULL, NULL),
  (48, 'Gustav', 'Hebelmeier', NULL, 'm', 1898, 19, NULL, NULL, 281556.15),
  (53, 'Mathilde', 'Ventilmüller', 'Die Frühphasen-Füchsin', 'w', 1898, 15, NULL, NULL, 219687.94),
  (4, 'Klaudius', 'vom Hafer', 'Das Sicherheitspferd', 'm', 1919, 4, 3, 3, 12.5),
  (13, 'Fritz', 'Prompt', NULL, 'm', 1904, 11, 1, 2, 85.0),
  (14, 'Emil', 'Schampus', NULL, 'm', 1899, 12, 8, 12, 140.0),
  (15, 'Egon', 'Ventilbauer', NULL, 'm', 1881, 16, 4, 5, 864.79),
  (16, 'Gertrud', 'Zündhofer', NULL, 'w', 1874, 14, 2, 1, 633.32),
  (18, 'Heinrich', 'Relaismann', NULL, 'm', 1902, 13, 8, 12, 671.53),
  (19, 'Käthe', 'Kurbelinger', NULL, 'w', 1905, 13, 8, 12, NULL),
  (20, 'Egon', 'Schaltberger', NULL, 'm', 1884, 16, 1, 2, 832.8),
  (21, 'Karl', 'Kurbelmann', NULL, 'm', 1900, 12, 8, 12, 614.02),
  (23, 'Bruno', 'Spuleninger', NULL, 'm', 1899, 13, 8, 12, 715.71),
  (24, 'Ernst', 'Zündberger', NULL, 'm', 1875, 12, 8, 12, 634.81),
  (25, 'Rosa', 'Röhrenmann', NULL, 'w', 1878, 13, 8, 12, 708.31),
  (27, 'Walter', 'Ventilinger', NULL, 'm', 1898, 11, 3, 3, 2872.43),
  (29, 'Käthe', 'Ölhuber', 'Die Zehnfach-Ingenieurin', 'w', 1875, 11, 1, 2, 4861.06),
  (31, 'Rudolf', 'Röhrenhofer', NULL, 'm', 1893, 12, 8, 12, 246.42),
  (33, 'Theo', 'Zündschmidt', NULL, 'm', 1870, 16, 1, 2, 620.62),
  (34, 'Egon', 'Kurbelbauer', NULL, 'm', 1885, 16, 4, 5, 245.01),
  (37, 'Otto', 'Kupfermeier', NULL, 'm', 1870, 12, 8, 12, 698.36),
  (38, 'Hans', 'Lochstein', NULL, 'm', 1899, 16, 1, 2, 418.46),
  (39, 'Wilhelmine', 'Hebelschmidt', NULL, 'w', 1899, 17, 8, 12, 553.17),
  (40, 'Theo', 'Spulenhuber', NULL, 'm', 1875, 12, 8, 12, 205.51),
  (41, 'Gertrud', 'Spulenberger', NULL, 'w', 1886, 16, 4, 5, 520.58),
  (42, 'Lotte', 'Kupferhuber', NULL, 'w', 1891, 11, 3, 3, 3325.18),
  (43, 'Lotte', 'Nietenberger', NULL, 'w', 1899, 11, 3, 3, 1536.01),
  (44, 'Theo', 'Takthuber', NULL, 'm', 1880, 16, 4, 5, NULL),
  (45, 'Käthe', 'Spulenberger', NULL, 'w', 1886, 17, 8, 12, NULL),
  (47, 'Hans', 'Lochinger', NULL, 'm', 1883, 16, 4, 5, 100.58),
  (49, 'Gustav', 'Hebelinger', NULL, 'm', 1883, 16, 4, 5, 113.78),
  (50, 'Walter', 'Hebelmüller', NULL, 'm', 1870, 16, 1, 2, NULL),
  (51, 'Lotte', 'Röhrenmüller', NULL, 'w', 1882, 13, 8, 12, 490.0),
  (52, 'Walter', 'Zahnmeier', NULL, 'm', 1886, 12, 8, 12, 523.45),
  (54, 'Frieda', 'Zahnmann', NULL, 'w', 1890, 16, 1, 2, 399.25);

ALTER TABLE firma
  ADD FOREIGN KEY (GruenderID) REFERENCES person(PersonID),
  ADD FOREIGN KEY (LeiterID)   REFERENCES person(PersonID);

INSERT INTO maschine (MaschineID, Bezeichnung, FirmaID, Baujahr, Zahnraeder, Status) VALUES
  (1, 'ORAKEL-7', 1, 1926, 175000, 'defekt'),
  (2, 'ORAKEL-6', 1, 1925, 120000, 'in Betrieb'),
  (3, 'ORAKEL-8', 1, NULL, NULL, 'angekündigt'),
  (4, 'KLAUDE-3', 3, 1926, 130000, 'in Betrieb'),
  (5, 'GROLL-1', 10, 1926, 9000, 'in Betrieb'),
  (6, 'ZWILLING-1', 6, 1926, 140000, 'in Betrieb'),
  (7, 'LAMA-2', 5, 1925, 70000, 'in Betrieb'),
  (8, 'KOPILOT', 7, 1926, 60000, 'in Betrieb'),
  (9, 'Rechenkachel H-100', 4, 1925, 800, 'in Betrieb'),
  (10, 'Robotaxi-Droschke', 2, NULL, NULL, 'angekündigt'),
  (11, 'KLAUDE-2', 3, 1924, 90000, 'defekt');

INSERT INTO luftschiff (LuftschiffID, Name, Baujahr, Laenge_m, HerstellerID) VALUES
  (1, 'LZ 127 Hindenbug', 1926, 245, 8),
  (2, 'LZ 126 Skalierung', 1925, 213, 8),
  (3, 'Starschiff', 1926, 120, 2);

INSERT INTO fahrt (FahrtID, LuftschiffID, Abfahrt, StartStadtID, ZielStadtID) VALUES
  (1, 1, '1926-10-01 18:00:00', 3, 4),
  (2, 2, '1926-10-07 09:00:00', 4, 1),
  (3, 1, '1926-10-13 19:00:00', 1, 2),
  (4, 3, '1926-10-14 06:00:00', 2, 1),
  (5, 2, '1926-10-20 12:00:00', 1, 6);

INSERT INTO passage (FahrtID, PersonID, Klasse, Kabine) VALUES
  (1, 10, 'Zweite', 'B07'),
  (1, 11, 'Erste', 'A01'),
  (1, 12, 'Erste', 'Brücke'),
  (1, 16, 'Dritte', NULL),
  (1, 20, 'Zweite', NULL),
  (1, 22, 'Dritte', NULL),
  (1, 29, 'Zweite', NULL),
  (1, 53, 'Zweite', NULL),
  (1, 54, 'Zweite', NULL),
  (2, 5, 'Erste', 'A02'),
  (2, 9, 'Zweite', 'B04'),
  (2, 12, 'Erste', 'Brücke'),
  (2, 27, 'Zweite', NULL),
  (2, 28, 'Zweite', NULL),
  (2, 30, 'Zweite', NULL),
  (2, 32, 'Zweite', NULL),
  (2, 33, 'Dritte', NULL),
  (2, 42, 'Dritte', NULL),
  (3, 1, 'Erste', 'A01'),
  (3, 2, 'Erste', 'A02'),
  (3, 3, 'Erste', 'A03'),
  (3, 4, 'Dritte', 'Stall'),
  (3, 5, 'Erste', 'A04'),
  (3, 6, 'Erste', 'A05'),
  (3, 7, 'Erste', 'A06'),
  (3, 8, 'Zweite', 'B03'),
  (3, 9, 'Zweite', 'B02'),
  (3, 10, 'Zweite', 'B01'),
  (3, 11, 'Erste', 'A07'),
  (3, 12, 'Erste', 'Brücke'),
  (3, 13, 'Dritte', NULL),
  (3, 14, 'Dritte', NULL),
  (3, 17, 'Zweite', 'B10'),
  (3, 18, 'Dritte', NULL),
  (3, 19, 'Dritte', NULL),
  (3, 21, 'Dritte', NULL),
  (3, 23, 'Dritte', NULL),
  (3, 24, 'Dritte', NULL),
  (3, 25, 'Dritte', NULL),
  (3, 26, 'Erste', 'A22'),
  (3, 31, 'Dritte', NULL),
  (3, 34, 'Zweite', 'B39'),
  (3, 35, 'Erste', 'A27'),
  (3, 36, 'Zweite', 'B16'),
  (3, 37, 'Dritte', NULL),
  (3, 39, 'Dritte', NULL),
  (3, 40, 'Dritte', NULL),
  (3, 44, 'Erste', 'A20'),
  (3, 45, 'Dritte', NULL),
  (3, 46, 'Zweite', 'B36'),
  (3, 47, 'Dritte', NULL),
  (3, 50, 'Zweite', 'B25'),
  (3, 51, 'Dritte', NULL),
  (3, 52, 'Dritte', NULL),
  (4, 1, 'Erste', 'Cockpit'),
  (4, 2, 'Zweite', 'C03'),
  (4, 15, 'Zweite', NULL),
  (4, 38, 'Zweite', NULL),
  (4, 41, 'Zweite', NULL),
  (4, 43, 'Dritte', NULL),
  (4, 48, 'Zweite', NULL),
  (4, 49, 'Zweite', NULL);

INSERT INTO ort (OrtID, Bezeichnung, Deck, LuftschiffID) VALUES
  (1, 'Maschinensaal', 'B', 1),
  (2, 'Pitch-Salon', 'A', 1),
  (3, 'Bibliothek', 'A', 1),
  (4, 'Bar Skalierungsgesetz', 'A', 1),
  (5, 'Lichtspielsaal', 'A', 1),
  (6, 'Frachtraum und Stall', 'C', 1),
  (7, 'Funkraum', 'B', 1),
  (8, 'Speisesaal', 'A', 1),
  (9, 'Promenadendeck', 'A', 1),
  (10, 'Kapitänsbrücke', 'A', 1),
  (11, 'Motorgondel', 'C', 1),
  (12, 'Startrampe', NULL, 3);

INSERT INTO sichtung (SichtungID, PersonID, OrtID, Zeitpunkt) VALUES
  (1, 12, 10, '1926-10-13 19:00:00'),
  (2, 34, 4, '1926-10-13 19:00:00'),
  (3, 24, 4, '1926-10-13 19:08:00'),
  (4, 46, 3, '1926-10-13 19:11:00'),
  (5, 44, 4, '1926-10-13 19:13:00'),
  (6, 23, 11, '1926-10-13 19:28:00'),
  (7, 26, 5, '1926-10-13 19:36:00'),
  (8, 4, 6, '1926-10-13 20:00:00'),
  (9, 36, 5, '1926-10-13 20:00:00'),
  (10, 18, 9, '1926-10-13 20:07:00'),
  (11, 50, 4, '1926-10-13 20:07:00'),
  (12, 17, 2, '1926-10-13 20:10:00'),
  (13, 18, 11, '1926-10-13 20:16:00'),
  (14, 26, 5, '1926-10-13 20:26:00'),
  (15, 2, 8, '1926-10-13 20:30:00'),
  (16, 24, 2, '1926-10-13 20:42:00'),
  (17, 51, 7, '1926-10-13 20:44:00'),
  (18, 3, 3, '1926-10-13 20:45:00'),
  (19, 1, 7, '1926-10-13 20:50:00'),
  (20, 18, 4, '1926-10-13 20:54:00'),
  (21, 21, 9, '1926-10-13 20:57:00'),
  (22, 2, 2, '1926-10-13 21:00:00'),
  (23, 5, 4, '1926-10-13 21:00:00'),
  (24, 6, 5, '1926-10-13 21:00:00'),
  (25, 10, 3, '1926-10-13 21:00:00'),
  (26, 12, 10, '1926-10-13 21:00:00'),
  (27, 13, 1, '1926-10-13 21:02:00'),
  (28, 17, 9, '1926-10-13 21:02:00'),
  (29, 1, 4, '1926-10-13 21:05:00'),
  (30, 11, 3, '1926-10-13 21:05:00'),
  (31, 21, 5, '1926-10-13 21:07:00'),
  (32, 40, 4, '1926-10-13 21:08:00'),
  (33, 7, 9, '1926-10-13 21:10:00'),
  (34, 35, 7, '1926-10-13 21:10:00'),
  (35, 14, 1, '1926-10-13 21:12:00'),
  (36, 1, 1, '1926-10-13 21:14:00'),
  (37, 3, 3, '1926-10-13 21:15:00'),
  (38, 4, 1, '1926-10-13 21:16:00'),
  (39, 9, 2, '1926-10-13 21:20:00'),
  (40, 51, 9, '1926-10-13 21:24:00'),
  (41, 13, 8, '1926-10-13 21:25:00'),
  (42, 39, 9, '1926-10-13 21:28:00'),
  (43, 2, 2, '1926-10-13 21:30:00'),
  (44, 5, 4, '1926-10-13 21:30:00'),
  (45, 14, 4, '1926-10-13 21:33:00'),
  (46, 1, 6, '1926-10-13 21:38:00'),
  (47, 4, 6, '1926-10-13 21:40:00'),
  (48, 35, 7, '1926-10-13 21:41:00'),
  (49, 3, 3, '1926-10-13 21:45:00'),
  (50, 7, 8, '1926-10-13 21:45:00'),
  (51, 35, 4, '1926-10-13 21:46:00'),
  (52, 6, 5, '1926-10-13 21:50:00'),
  (53, 2, 2, '1926-10-13 21:55:00'),
  (54, 34, 2, '1926-10-13 21:59:00'),
  (55, 5, 4, '1926-10-13 22:00:00'),
  (56, 11, 8, '1926-10-13 22:00:00'),
  (57, 37, 7, '1926-10-13 22:07:00'),
  (58, 1, 2, '1926-10-13 22:10:00'),
  (59, 2, 1, '1926-10-13 22:20:00'),
  (60, 31, 3, '1926-10-13 22:23:00'),
  (61, 47, 9, '1926-10-13 22:23:00'),
  (62, 3, 1, '1926-10-13 22:25:00'),
  (63, 4, 1, '1926-10-13 22:30:00'),
  (64, 8, 1, '1926-10-13 22:35:00'),
  (65, 45, 9, '1926-10-13 22:35:00'),
  (66, 9, 1, '1926-10-13 22:40:00'),
  (67, 46, 5, '1926-10-13 22:42:00'),
  (68, 10, 1, '1926-10-13 22:45:00'),
  (69, 12, 10, '1926-10-13 23:00:00'),
  (70, 52, 5, '1926-10-13 23:00:00'),
  (71, 17, 4, '1926-10-13 23:07:00'),
  (72, 45, 2, '1926-10-13 23:08:00'),
  (73, 24, 9, '1926-10-13 23:21:00'),
  (74, 25, 3, '1926-10-13 23:23:00'),
  (75, 21, 8, '1926-10-13 23:30:00'),
  (76, 46, 8, '1926-10-13 23:47:00'),
  (77, 47, 8, '1926-10-13 23:50:00'),
  (78, 26, 4, '1926-10-13 23:54:00'),
  (79, 36, 4, '1926-10-13 23:56:00'),
  (80, 19, 9, '1926-10-13 23:58:00');

INSERT INTO beweisstueck (BeweisID, Bezeichnung, FundortID, Fundzeit, Gewicht_g, BesitzerID) VALUES
  (1, 'Gestanzte Lochkarte mit einem X', 1, '1926-10-13 22:36:00', 3, 1),
  (2, 'Haferkrümel', 1, '1926-10-13 22:37:00', 1, 4),
  (3, 'Leeres Champagnerglas', 1, '1926-10-13 22:38:00', 180, 14),
  (4, 'Notizzettel: Bitte sei hilfreich', 1, '1926-10-13 22:39:00', 2, 13),
  (5, 'Manuskript: Über die Gefahren, Band 7', 3, '1926-10-13 22:50:00', 2400, 3),
  (6, 'Lederjackenknopf', 4, '1926-10-13 23:00:00', 4, 5),
  (7, 'Prospekt: Zum Mars bis 1928', 9, '1926-10-13 23:10:00', 50, NULL),
  (8, 'Unbekannter Handschuh', 7, '1926-10-13 23:20:00', 60, NULL),
  (9, 'Goldene Rechenwalze', 6, '1926-10-14 03:20:00', 12000, 2),
  (10, 'Kiste mit Aufschrift GROLL', 6, '1926-10-14 03:21:00', NULL, 1);

INSERT INTO telegramm (TelegrammID, AbsenderID, EmpfaengerID, Gesendet, Text, Kosten) VALUES
  (1, 1, 1, '1926-01-01 00:01:00', 'ERINNERUNG STOP ROBOTAXI NAECHSTES JAHR STOP', 1.1),
  (2, 1, 2, '1926-10-10 08:00:00', 'SIE SIND NICHT OFFEN STOP ICH VERKLAGE SIE STOP', 2.4),
  (3, 2, 1, '1926-10-10 08:05:00', 'BITTE NICHT STOP BIETE 9,74 MARK FUER IHR TELEGRAPHENNETZ STOP', 3.3),
  (4, 3, 2, '1926-10-11 09:30:00', 'BITTE LANGSAMER STOP HABE 300 SEITEN BEDENKEN STOP', 5.0),
  (5, 2, 9, '1926-10-12 10:00:00', 'EXKLUSIV STOP ORAKEL-8 KOMMT BALD STOP DEFINIERE BALD SPAETER STOP', 3.1),
  (6, 6, 7, '1926-10-12 15:00:00', 'BESUCHEN SIE MEIN METAVERSUM STOP SONST KOMMT NIEMAND STOP', 2.9),
  (7, 7, 6, '1926-10-12 15:30:00', 'NEIN STOP', 0.4),
  (8, 11, 2, '1926-10-12 17:00:00', 'SCHECK ANBEI STOP BITTE KOPILOT ERWAEHNEN STOP', 2.2),
  (9, 1, 5, '1926-10-13 20:52:00', 'WALZE HEUTE NACHT STOP GROLL WIRD GROESSER ALS ORAKEL STOP', 4.2),
  (10, 5, 1, '1926-10-13 21:01:00', 'KACHELN LIEFERBAR STOP NUR GEGEN VORKASSE STOP', 2.8),
  (11, 14, 1, '1926-10-13 21:35:00', 'SAAL FREI STOP', 0.8),
  (12, 9, 8, '1926-10-13 23:05:00', 'TIPP STOP DAS PFERD WEISS ETWAS STOP', 1.6),
  (13, 2, 2, '1926-10-14 00:30:00', 'NOTIZ AN MICH STOP NICHT PANISCH WIRKEN STOP', 1.2),
  (14, 15, 1, '1926-10-02 18:00:00', 'KAUFE ALLES STOP', 0.84),
  (15, 16, 1, '1926-10-10 08:00:00', 'IST ES SCHON AGI STOP', 2.28),
  (16, 17, 6, '1926-10-05 08:00:00', 'HABE IDEE FUER DENKMASCHINE STOP', 0.9),
  (17, 18, 3, '1926-10-02 16:00:00', 'BITTE UM AUTOGRAMM STOP', 2.23),
  (18, 19, 6, '1926-10-12 10:00:00', 'KAUFE ALLES STOP', 1.19),
  (19, 20, 5, '1926-10-09 13:00:00', 'BITTE UM AUTOGRAMM STOP', 1.48),
  (20, 21, 1, '1926-10-05 08:00:00', 'ERBITTE INVESTITION STOP', 0.6),
  (21, 22, 6, '1926-10-05 12:00:00', 'KAUFE ALLES STOP', 0.88),
  (22, 23, 2, '1926-10-02 15:00:00', 'BITTE UM AUTOGRAMM STOP', 2.29),
  (23, 24, 2, '1926-10-03 17:00:00', 'IST ES SCHON AGI STOP', 2.32),
  (24, 25, 5, '1926-10-07 09:00:00', 'BITTE UM AUTOGRAMM STOP', 0.67),
  (25, 26, 3, '1926-10-05 14:00:00', 'IST ES SCHON AGI STOP', 1.79);

INSERT INTO zahlung (ZahlungID, ZahlerID, EmpfaengerID, Betrag, Datum, Zweck) VALUES
  (1, 11, 2, 10000000.0, '1926-09-01', 'Strategische Partnerschaft'),
  (2, 2, 5, 4000000.0, '1926-09-15', 'Rechenkacheln'),
  (3, 6, 5, 3500000.0, '1926-09-20', 'Rechenkacheln'),
  (4, 7, 5, 3000000.0, '1926-09-22', 'Rechenkacheln'),
  (5, 3, 5, 1500000.0, '1926-09-25', 'Rechenkacheln'),
  (6, 3, 4, 12.5, '1926-10-01', 'Hafer'),
  (7, 2, 13, 85.0, '1926-10-01', 'Praktikum (Bezahlung in Erfahrung)'),
  (8, 1, 5, 2500000.0, '1926-10-13', 'Rechenkacheln (dringend)'),
  (9, 1, 14, 500.0, '1926-10-13', 'Champagner und Schweigen'),
  (10, 1, 9, 1000.0, '1926-10-14', 'Wohlwollende Berichterstattung'),
  (11, 17, 2, 23113.94, '1926-06-10', 'Frühphasen-Investition'),
  (12, 22, 7, 5290.31, '1926-06-08', 'Frühphasen-Investition'),
  (13, 22, 7, 6113.35, '1926-10-23', 'Frühphasen-Investition'),
  (14, 28, 1, 68238.27, '1926-09-26', 'Frühphasen-Investition'),
  (15, 28, 7, 57150.81, '1926-07-14', 'Frühphasen-Investition'),
  (16, 30, 7, 67749.79, '1926-06-24', 'Frühphasen-Investition'),
  (17, 30, 3, 68820.07, '1926-08-15', 'Frühphasen-Investition'),
  (18, 32, 7, 61387.27, '1926-08-03', 'Frühphasen-Investition'),
  (19, 36, 1, 5670.55, '1926-10-18', 'Frühphasen-Investition'),
  (20, 36, 1, 14138.85, '1926-09-18', 'Frühphasen-Investition'),
  (21, 48, 1, 35569.94, '1926-10-15', 'Frühphasen-Investition'),
  (22, 53, 1, 36658.36, '1926-07-12', 'Frühphasen-Investition');

INSERT INTO aussage (AussageID, ZeugeID, BetrifftID, Zeitpunkt, Inhalt, Glaubwuerdigkeit) VALUES
  (1, 4, 1, '1926-10-13 23:30:00', 'Herr Moschus bat mich, eine goldene Walze zu tragen. Das konnte ich leider nicht verantworten.', 10),
  (2, 1, 2, '1926-10-13 23:35:00', 'Altmann hat die Walze selbst versteckt. Für die Presse.', 2),
  (3, 2, 1, '1926-10-13 23:40:00', 'Ich würde nie schlecht über Herrn Moschus reden. Aber er war es.', 6),
  (4, 5, 1, '1926-10-13 23:45:00', 'Ich verkaufe an alle. Auch an Diebe. Besonders an Diebe.', 7),
  (5, 14, 1, '1926-10-13 23:50:00', 'Ich habe nichts gesehen. Für 500 Mark sehe ich grundsätzlich nichts.', 4),
  (6, 3, 1, '1926-10-13 23:55:00', 'Genau dieses Szenario steht auf Seite 212 meines Berichts.', 8),
  (7, 13, 2, '1926-10-14 00:05:00', 'Ich habe der Maschine nur gesagt, sie soll sich Mühe geben.', 5),
  (8, 6, 7, '1926-10-14 00:10:00', 'Pichler war es. Oder jemand im Metaversum. Kommt jemand ins Metaversum?', 1),
  (9, 9, 4, '1926-10-14 00:15:00', 'Das Pferd war um 21:16 im Maschinensaal. Es wirkte besorgt.', 9),
  (10, 10, 1, '1926-10-14 00:20:00', 'Die Lochkarte stammt eindeutig aus einer Moschus-Stanzmaschine.', 9),
  (11, 7, 6, '1926-10-14 00:25:00', 'Ich habe Herrn Zuckerbäcker schon vor Ihnen indiziert.', 3),
  (12, 11, 2, '1926-10-14 00:30:00', 'Altmann? Den habe ich bezahlt. Der war beschäftigt.', 5),
  (13, 46, 1, '1926-10-14 00:10:00', 'Die Person sprach ständig von Skalierung.', 4),
  (14, 17, 1, '1926-10-14 00:50:00', 'Es roch nach Rakete.', 4),
  (15, 18, 5, '1926-10-14 00:29:00', 'Es roch nach Rakete.', 2),
  (16, 36, 7, '1926-10-14 01:27:00', 'Ich weiß nichts, aber ich habe eine Meinung.', 2),
  (17, 39, 1, '1926-10-14 01:06:00', 'Es roch nach Rakete.', 4),
  (18, 25, 13, '1926-10-14 01:56:00', 'Ich habe jemanden mit Lederjacke gesehen.', 2);

-- Ein eigener Benutzer für die Ermittlungen (DCL)
CREATE USER IF NOT EXISTS 'ermittler'@'%' IDENTIFIED BY 'lupe1926';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE VIEW, SHOW VIEW ON detektei.* TO 'ermittler'@'%';
FLUSH PRIVILEGES;

