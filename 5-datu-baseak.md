# Datu-baseak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** intranetaren datu-basea (MySQL) eta sentsoreen datu-basea (MongoDB).
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Intranetaren datu-basea (MySQL)

- Zerbitzaria: VM 111 (`intranet-web-glpi-sftp`, 192.168.1.22), **MySQL 8.4**.
- Datu-basea: `intranet_db` (utf8mb4).
- Webaren erabiltzailea: `intranet_web@localhost`.
- `event_scheduler = ON` (gertaera programatuak martxan).

| Taula | Zertarako |
|---|---|
| `erabiltzaileak` | Intraneteko erabiltzaileak (`id`, `izena`, `pasahitza`) |
| `iruzkinak` | Iruzkinak (`id`, `erabiltzaile_id`, `testua`, `data`) |
| `historikoa` | Aldaketa guztien historikoa (triggerrek betetzen dute) |
| `ataza_loga` | Ataza automatikoen loga (noiz, emaitza, mezua) |
| `eguneko_estatistikak` | Eguneko laburpena (gertaera batek betetzen du) |
| `v_erabiltzaileak`, `v_iruzkinak` | Bistak (pasahitzik gabe) |

![MySQL zerbitzaria eta taulak](irudiak/db-01-mysql.png)

---

## 2. Erabiltzaileak, rolak eta bistak

| Erabiltzailea | Nondik | Baimenak |
|---|---|---|
| `intranet_web` | localhost | Weba. `EXECUTE` bakarrik: prozedurak deitu besterik ezin du |
| `admin_intranet` | `192.168.1.%` (LAN bakarrik) | `intranet_db` osoa + erabiltzaileak sortu |
| `IT-Tuning` | % | `intranet_db` osoa |
| `Arreta-Tuning`, `Finantzak-Tuning`, `Tailer-Tuning` | % | Bistak bakarrik (`SELECT`) |
| `glpi` | localhost | `glpi` datu-basea bakarrik |

Bistek ez dute pasahitzik erakusten: `v_erabiltzaileak` (`id`, `izena`) eta `v_iruzkinak`.

**Bisten konfigurazioa (`information_schema.VIEWS`):**

| Bista | Zutabeak | Jatorria | `DEFINER` / segurtasuna | Nork erabiltzen du |
|---|---|---|---|---|
| `v_erabiltzaileak` | `id`, `izena` | `erabiltzaileak` (`pasahitza` kanpoan) | `admin_intranet@192.168.1.%` · `SQL SECURITY DEFINER` | Arreta, Finantzak, Tailer (`SELECT`) |
| `v_iruzkinak` | `id`, `erabiltzaile_id`, `testua`, `data` | `iruzkinak` | `admin_intranet@192.168.1.%` · `SQL SECURITY DEFINER` | Arreta, Finantzak, Tailer (`SELECT`) |

```sql
CREATE VIEW v_erabiltzaileak AS SELECT id, izena FROM erabiltzaileak;
CREATE VIEW v_iruzkinak AS SELECT id, erabiltzaile_id, testua, data FROM iruzkinak;
GRANT SELECT ON intranet_db.v_erabiltzaileak TO 'Arreta-Tuning'@'%';
GRANT SELECT ON intranet_db.v_iruzkinak      TO 'Arreta-Tuning'@'%';
-- berdin Finantzak-Tuning eta Tailer-Tuning
```

`SQL SECURITY DEFINER` denez, bista sortzailearen baimenekin exekutatzen da: sail-erabiltzaileek bistak irakur ditzakete, baina **ez dute taula bakar baten gaineko baimenik** (ezin dute `erabiltzaileak.pasahitza` ikusi, ezta ezer aldatu ere).

**Baimenak erabiltzaile bakoitzeko (`SHOW GRANTS`):**

| Erabiltzailea (saila) | `SHOW GRANTS` |
|---|---|
| `intranet_web@localhost` | `EXECUTE ON intranet_db.*` |
| `admin_intranet@192.168.1.%` | `ALL ON intranet_db.*`, `CREATE USER`, `ROLE_ADMIN`, `SELECT ON mysql.*` |
| `IT-Tuning@%` | `ALL ON intranet_db.* WITH GRANT OPTION` |
| `Arreta-Tuning@%`, `Finantzak-Tuning@%`, `Tailer-Tuning@%` | `SELECT` bi bistetan bakarrik |
| `glpi@localhost` | `ALL ON glpi.*` |

**Justifikazioa:** sail bakoitzak behar duena bakarrik du (pribilegio minimoa). Weba eta GLPI `localhost`-etik bakarrik konekta daitezke, eta administratzailea LAN-etik bakarrik.

**Administratzailea sare lokaletik bakarrik:** `admin_intranet` lehen `192.168.%.%`-tik konekta zitekeen (kanpoko 192.168.71.x sarea barne). Orain `192.168.1.%` bakarrik (VM-en LAN-a). Bi bisten `DEFINER`-a zenez, lehenik bistak `root`-era aldatu ziren, gero erabiltzailea berrizendatu (`RENAME USER`, baimenak eta pasahitza mantenduz) eta azkenik bistak erabiltzaile berrira itzuli. Kanpotik DBeaver-ekin konektatzeko, SSH tunela VM 111-era.

![admin_intranet LAN-ean bakarrik](irudiak/db-02c-admin-lan.png)

![Erabiltzaileak](irudiak/db-02-erabiltzaileak.png)

**Pribilegio minimoa:** weba prozeduren bidez bakarrik ibiltzen denez, `intranet_web`-i taulen gaineko baimen zuzenak kendu zaizkio (`REVOKE SELECT, INSERT` eta `REVOKE DELETE`). Orain `EXECUTE` bakarrik du. Prozedurak `SQL SECURITY DEFINER` dira, beraz taulak ukitu ditzakete, baina weba ezin da taulara zuzenean sartu (adibidez SQL injekzio baten bidez). Ondoren weba osorik probatu zen (zerrenda, gehitu, ezabatu, login okerra):

![intranet_web EXECUTE bakarrik eta weba probatuta](irudiak/db-02b-revoke.png)

---

## 3. Prozedurak, funtzioak eta triggerrak

Weba datu-basearekin **prozeduren bidez bakarrik** ibiltzen da (`CALL`). SQL guztia: [`sql/intranet_db_automatizazioa.sql`](sql/intranet_db_automatizazioa.sql).

**CRUD prozedurak (weba):**

| Prozedura | PHP | Zer egiten du |
|---|---|---|
| `erabiltzailea_egiaztatu(izena, pasahitza)` | `login` | Login zuzena bada, `id` eta `izena` |
| `iruzkinak_lortu()` | `getAll` | Iruzkin guztiak, berrienak lehenengo |
| `iruzkina_gehitu(erabiltzaile_id, testua)` | `insert` | Iruzkina gorde; `lerroak` itzuli |
| `iruzkina_ezabatu(id, erabiltzaile_id)` | `delete` | Egileak bakarrik ezaba dezake berea; `lerroak` itzuli |

`iruzkina_gehitu` eta `iruzkina_ezabatu` prozedurek `@app_erabiltzailea` ezartzen dute. Horrela triggerrek historikoan gordetzen dute **intraneteko zein erabiltzailek** egin duen aldaketa.

**Ataza-prozedurak (gertaerek deitzen dituzte):**

| Prozedura | Zer egiten du |
|---|---|
| `pr_eguneko_estatistikak(eguna)` | Egun baten estatistikak kalkulatu (`NULL` = atzo). `ataza_loga`-n idazten du |
| `pr_historikoa_garbitu(egunak)` | N egun baino zaharragoa den historikoa ezabatu, 5000ko loteka (`WHILE`). 30 egun baino gutxiago → errorea. Erroreak `HANDLER` batekin `ataza_loga`-n gordetzen dira |

**Funtzioak:**

| Funtzioa | Itzultzen du |
|---|---|
| `fn_iruzkin_kopurua(erabiltzaile_id)` | Erabiltzaile baten iruzkin kopurua |
| `fn_aldaketa_kopurua(taula, egunak)` | Azken N egunetako aldaketak (`NULL` = taula guztiak) |
| `fn_azken_aldaketa(taula, id)` | Erregistro baten azken aldaketa: `DELETE \| data \| erabiltzailea` |

**Triggerrak:**

| Triggerra | Noiz | Zer egiten du |
|---|---|---|
| `trg_iruzkinak_bi_balidatu` | BEFORE INSERT | Hutsuneak kendu; iruzkina hutsik edo 1000 karaktere baino luzeagoa → errorea |
| `trg_iruzkinak_ai` / `_au` / `_ad` | AFTER INSERT / UPDATE / DELETE | `historikoa`-n gorde (aurreko eta ondorengo datuak JSON-en) |
| `trg_erabiltzaileak_ai` / `_au` / `_ad` | AFTER INSERT / UPDATE / DELETE | `historikoa`-n gorde. **Pasahitza ez da inoiz gordetzen**, `pasahitza_aldatuta: true/false` bakarrik |

![Prozedurak, funtzioak eta triggerrak](irudiak/db-03-prozedurak.png)

![Funtzioak probatzen](irudiak/db-03b-funtzioak.png)

---

## 4. MongoDB (sentsoreak)

VM 106 (`192.168.71.245`): MongoDB, Arduino sentsoreen datuetarako. Arduino UNO R4 WiFi-k WiFi bidez bidaltzen ditu tenperatura, hezetasuna, soinua eta mugimendua (ikus [Jasangarritasuna](8-jasangarritasuna.md#5-sentsoreen-monitorizazio-estazioa)).

**Datuak bidaltzen dituen estazioa (Arduino UNO R4 WiFi eta sentsoreak):**

![](irudiak/ira-03-sentsoreak.jpg)

---

## 5. Historikoa: aldaketa guztiak gordetzen dira

`historikoa` taulak gordetzen du: taula, eragiketa (INSERT/UPDATE/DELETE), erregistroaren id-a, aurreko datuak, datu berriak, MySQL erabiltzailea (`SESSION_USER()`), intraneteko erabiltzailea eta data. Iruzkin bat ezabatzen bada ere, bere testua historikoan geratzen da.

**Proba (2026-12-14):** intranetean `Historikoa proba` iruzkina idatzi eta ezabatu genuen Luken erabiltzailearekin. Triggerrek bi lerroak automatikoki sortu zituzten:

![Historikoa: weban egindako proba](irudiak/db-05-historikoa.png)

**Balidazioa:** zuriunez bakarrik osatutako iruzkina ukatu egiten da (`ERROR 1644`), eta ez da ezer gordetzen (4 iruzkin lehen eta ondoren). Weban ere errorea ematen du.

![Balidazio-triggerra](irudiak/db-06-balidazioa.png)

---

## 6. Ataza automatizatuak (EVENT)

| Gertaera | Noiz | Zer |
|---|---|---|
| `ev_eguneko_estatistikak` | Egunero 00:05 | `CALL pr_eguneko_estatistikak(NULL)`: atzoko estatistikak |
| `ev_historikoa_garbitu` | Igandero 03:00 | `CALL pr_historikoa_garbitu(365)`: urtebete baino zaharragoa den historikoa ezabatu |

Exekuzio bakoitza `ataza_loga` taulan geratzen da (`OK` edo `ERROREA`).

**Proba:** minutu batera exekutatzen den proba-gertaera bat sortu genuen (`ev_proba`, `ON SCHEDULE AT CURRENT_TIMESTAMP + INTERVAL 1 MINUTE`, `ON COMPLETION NOT PRESERVE`). 12:56:22an bakarrik exekutatu zen: `eguneko_estatistikak` bete zuen, `ataza_loga`-n `OK` idatzi zuen eta gero desagertu egin zen.

![Gertaerak eta proba-gertaera](irudiak/db-07-gertaerak.png)

`pr_historikoa_garbitu(10)` deitzean errorea ematen du (gutxienez 30 egun) eta `ataza_loga`-n `ERROREA` gisa geratzen da:

![Garbiketa-prozeduraren errore-kontrola](irudiak/db-07b-garbitu.png)

**Babeskopia:** VM 111-ko cron-ak egunero 22:00etan `intranet_db` kopiatzen du (`/root/scripts/babeskopia-intranet.sh`, ikus [Sistema eragileak](2-sistema-eragileak.md)). Lehen `--routines` bakarrik zuen, eta gertaerak ez ziren kopiatzen. `--triggers --events` gehitu zaizkio; orain kopiak 5 taula, 7 trigger, 6 prozedura, 3 funtzio eta 2 gertaera ditu:

![Babeskopiak gertaerak eta triggerrak ere kopiatzen ditu](irudiak/db-09-babeskopia.png)

---

## 7. Weba prozedurekin (PHP + CALL)

PHP fitxategiek klaseko patroia mantentzen dute (PDO, `prepare` / `bindParam` / `execute`, JSON erantzuna), baina SQL zuzenaren ordez prozedurak deitzen dituzte. `app.js` ez da aldatu: erantzunaren formatua berdina da.

| PHP | Lehen | Orain |
|---|---|---|
| `login` | `SELECT ... FROM erabiltzaileak` | `CALL erabiltzailea_egiaztatu(...)` |
| `getAll` | `SELECT ... FROM iruzkinak, erabiltzaileak` | `CALL iruzkinak_lortu()` |
| `insert` | `INSERT INTO iruzkinak ...` | `CALL iruzkina_gehitu(...)` |
| `delete` | `DELETE FROM iruzkinak ...` | `CALL iruzkina_ezabatu(...)` |

![PHP-ak CALL bidez](irudiak/db-08-php-call.png)

---

## 8. Errubrikarekin lotura (DBKS)

| Irizpidea | Non |
|---|---|
| Funtzioak (bat baino gehiago) | 3. atala: 3 funtzio |
| Prozedurak (bat baino gehiago) | 3. atala: 4 CRUD + 2 ataza-prozedura (IF, WHILE, HANDLER) |
| Triggerrak (bat baino gehiago) | 3. eta 5. atalak: 7 trigger (historikoa + balidazioa) |
| Ataza automatizatuak | 6. atala: 2 gertaera + `ataza_loga` |
| Bistak | 2. atala: `v_erabiltzaileak`, `v_iruzkinak` |
| Erabiltzaileak eta baimenak | 2. atala: pribilegio minimoa (`intranet_web` = `EXECUTE`), administratzailea LAN-etik bakarrik |
| Babeskopia (errutinak eta gertaerak barne) | 6. atala |
| Aplikazioa prozeduren bidez | 7. atala |

---

## Laburpena

- [x] Intranetaren datu-basea
- [x] Erabiltzaileak, rolak eta bistak
- [x] CRUD prozeduren bidez
- [x] Triggerrak eta taula historikoak
- [x] Ataza automatizatuak (gertaerak)
- [ ] MongoDB martxan

---

*TungTunning · 3. taldea · Datu-baseak*
