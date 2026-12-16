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
| `erabiltzaileak` | Intraneteko erabiltzaileak (`id`, `izena`, `pasahitza` hash-ekin, `gatza`) |
| `iruzkinak` | Iruzkinak (`id`, `erabiltzaile_id`, `testua`, `data`) |
| `historikoa` | Aldaketa guztien historikoa (triggerrek betetzen dute) |
| `ataza_loga` | Ataza automatikoen loga (noiz, emaitza, mezua) |
| `eguneko_estatistikak` | Eguneko laburpena (gertaera batek betetzen du) |
| `v_erabiltzaileak`, `v_iruzkinak` | Bistak (pasahitzik gabe), sailentzat |

![MySQL zerbitzaria eta taulak](irudiak/db-01-mysql.png)

---

## 2. Erabiltzaileak, rolak eta bistak

SQL osoa: [`sql/intranet_db_erabiltzaileak.sql`](sql/intranet_db_erabiltzaileak.sql) (bistak, rolak, erabiltzaileak eta baimenak).

**Diseinua (pribilegio minimoa):**

- Weba (`intranet_web`): prozedurak bakarrik (`EXECUTE`).
- Sailetako langileak: **bistak** bakarrik irakurri, ez taulak (punto de control: *"Selectik ez, bistak erabili"*).
- Baimenak **roletan** daude (pribilegio-taldeak); erabiltzaileek rola jasotzen dute.
- Administratzailea **sare lokaletik bakarrik**, ez kanpotik.

### 2.1. Rolak (pribilegio-taldeak)

| Rola | Baimenak | Nori emanda |
|---|---|---|
| `rola_irakurlea` | `SELECT` `v_erabiltzaileak` eta `v_iruzkinak` bistetan | `Arreta-Tuning`, `Finantzak-Tuning`, `Tailer-Tuning` |
| `rola_admin` | `ALL ON intranet_db.* WITH GRANT OPTION` | `IT-Tuning` |

```sql
CREATE ROLE 'rola_irakurlea', 'rola_admin';
GRANT SELECT ON intranet_db.v_erabiltzaileak TO 'rola_irakurlea';
GRANT SELECT ON intranet_db.v_iruzkinak      TO 'rola_irakurlea';
GRANT ALL PRIVILEGES ON intranet_db.* TO 'rola_admin' WITH GRANT OPTION;

GRANT 'rola_irakurlea' TO 'Arreta-Tuning'@'%', 'Finantzak-Tuning'@'%', 'Tailer-Tuning'@'%';
GRANT 'rola_admin'     TO 'IT-Tuning'@'%';
SET DEFAULT ROLE ALL TO 'Arreta-Tuning'@'%', 'Finantzak-Tuning'@'%', 'Tailer-Tuning'@'%', 'IT-Tuning'@'%';

-- Lehen zuzenean emandako baimenak kendu (orain roletik datoz)
REVOKE SELECT ON intranet_db.v_erabiltzaileak FROM 'Arreta-Tuning'@'%', ...;
REVOKE ALL PRIVILEGES, GRANT OPTION ON intranet_db.* FROM 'IT-Tuning'@'%';
```

**Justifikazioa:** sail berri bat edo langile berri bat gehitzean, rola ematea nahikoa da (`GRANT rola_irakurlea TO ...`). Sailek ikusi behar dutena aldatzen bada, rola bakarrik aldatzen da eta guztiei aplikatzen zaie. Aldaketa egin aurretik eta ondoren erabiltzaile bakoitzaren benetako baimenak konparatu ziren (`SHOW GRANTS ... USING`): **berdinak** dira, beraz inork ez du ezer galdu edo irabazi.

**Prozesua:** lehenik babeskopiak (datu-basea eta baimenak), gero rolak, eta erabiltzaile bakoitzaren baimenak lehengoekin konparatu. Berdinak ez balira, script-ak lehengo baimenak berriz emango zituzkeen eta geratu. Ondoren pasahitzak hashatu eta weba probatu:

![Prozesua urratsez urrats](irudiak/db-02h-prozesua.png)

![Rolak eta haien baimenak](irudiak/db-02d-rolak.png)

### 2.2. Erabiltzaileak eta baimenak

| Erabiltzailea | Nondik | Baimenak | Eginkizuna |
|---|---|---|---|
| `intranet_web` | `localhost` | `EXECUTE ON intranet_db.*` | Intranetaren PHP-a: prozedurak deitu bakarrik |
| `admin_intranet` | `192.168.1.%` (LAN bakarrik) | `ALL ON intranet_db.*`, `CREATE USER`, `ROLE_ADMIN`, `SELECT ON mysql.*` | Datu-basearen administratzailea (DBA) |
| `IT-Tuning` | `%` | `rola_admin` | IT saila: datu-basea kudeatu |
| `Arreta-Tuning`, `Finantzak-Tuning`, `Tailer-Tuning` | `%` | `rola_irakurlea` | Sailak: erabiltzaileak eta iruzkinak kontsultatu (bistak) |
| `glpi` | `localhost` | `ALL ON glpi.*` | GLPI aplikazioa (beste datu-basea) |

Sailetako kontuak `%` dira (LAN-eko edozein ekipotik), baina MySQL-ren ataka (3306) ez dago kanpotik irekita (ikus 2.4).

![Erabiltzaileak](irudiak/db-02-erabiltzaileak.png)

**`intranet_web`: `EXECUTE` bakarrik.** Weba prozeduren bidez bakarrik ibiltzen denez, taulen gaineko baimen zuzenak kendu zaizkio (`REVOKE SELECT, INSERT` eta `REVOKE DELETE`). Prozedurak `SQL SECURITY DEFINER` dira, beraz taulak ukitu ditzakete, baina weba ezin da taulara zuzenean sartu (adibidez SQL injekzio baten bidez). Ondoren weba osorik probatu zen (zerrenda, gehitu, ezabatu, login okerra):

![intranet_web EXECUTE bakarrik eta weba probatuta](irudiak/db-02b-revoke.png)

### 2.3. Bistak (ikuspegiak)

| Bista | Zutabeak | Jatorria | `DEFINER` / segurtasuna | Nork erabiltzen du |
|---|---|---|---|---|
| `v_erabiltzaileak` | `id`, `izena` | `erabiltzaileak` (`pasahitza` eta `gatza` kanpoan) | `admin_intranet@192.168.1.%` · `SQL SECURITY DEFINER` | `rola_irakurlea` (Arreta, Finantzak, Tailer) |
| `v_iruzkinak` | `id`, `erabiltzaile_id`, `testua`, `data` | `iruzkinak` | `admin_intranet@192.168.1.%` · `SQL SECURITY DEFINER` | `rola_irakurlea` (Arreta, Finantzak, Tailer) |

```sql
CREATE VIEW v_erabiltzaileak AS SELECT id, izena FROM erabiltzaileak;
CREATE VIEW v_iruzkinak AS SELECT id, erabiltzaile_id, testua, data FROM iruzkinak;
```

`SQL SECURITY DEFINER` denez, bista sortzailearen baimenekin exekutatzen da: sail-erabiltzaileek bistak irakur ditzakete, baina **ez dute taula bakar baten gaineko baimenik** (ezin dute `erabiltzaileak.pasahitza` ikusi, ezta ezer aldatu ere). MySQL-k ez du sinonimorik (`SYNONYM`); bistek betetzen dute funtzio hori, taulei izen eta eduki egokitua emanez.

### 2.4. Administratzailea: LAN-etik bai, kanpotik ez

MySQL-k kontua **erabiltzailea + jatorria** (`'admin_intranet'@'192.168.1.%'`) gisa gordetzen du. Konexio bat iristean, jatorriko IPa begiratzen du: `192.168.1.x` ez bada, `Access denied` ematen du, pasahitza zuzena izan arren.

- Lehen `192.168.%.%` zen (kanpoko 192.168.71.x sarea barne). Orain `192.168.1.%` (VM-en LAN-a). Bi bisten `DEFINER`-a zenez, lehenik bistak `root`-era aldatu ziren, gero erabiltzailea berrizendatu (`RENAME USER`, baimenak eta pasahitza mantenduz) eta azkenik bistak erabiltzaile berrira itzuli.
- **LAN-etik proba:** `mysql -h 192.168.1.22 -u admin_intranet -p` → konektatuta, `admin_intranet@192.168.1.%` kontuarekin.
- **Kanpotik proba:** ikasgelako sareko PC batetik (192.168.71.x) MySQL-ren ataka (3306) itxita dago pfSense-n; intraneta (443) bai.
- **Kanpotik DBeaver-ekin** (administratzailea etxetik edo ikasgelatik): *SSH* fitxan `192.168.71.240` (`admin3taldea`), eta *Main* fitxan host **`192.168.1.22`** (ez `localhost`). Horrela konexioa 192.168.1.22-tik iristen da MySQL-ra eta `192.168.1.%` kontuarekin bat egiten du. `localhost` jarriz gero, jatorria 127.0.0.1 litzateke eta ukatu egingo luke.

![admin_intranet LAN-ean bakarrik](irudiak/db-02c-admin-lan.png)

![Administratzailea LAN-etik konektatzen da](irudiak/db-02f-admin-lan-proba.png)

![Kanpotik MySQL ez dago eskuragarri](irudiak/db-02g-kanpotik.png)

### 2.5. Pasahitzak hash-ekin

Intraneteko pasahitzak ez dira testu garbian gordetzen: `pasahitza = SHA2(gatza + pasahitza, 256)`, eta erabiltzaile bakoitzak bere **gatza** (*salt*, 16 karaktere) du. Horrela bi erabiltzailek pasahitz bera badute ere, hash desberdinak dituzte.

- `gatza` zutabe berria; `pasahitza` `VARCHAR(255)`.
- Lehendik zeuden 3 pasahitzak transakzio batean bihurtu ziren: denak egiaztatu ondoren `COMMIT` (bestela `ROLLBACK`).
- `trg_erabiltzaileak_bi_hash` (BEFORE INSERT) eta `trg_erabiltzaileak_bu_hash` (BEFORE UPDATE): pasahitz berriak automatikoki hashatzen dituzte.
- `erabiltzailea_egiaztatu` prozedurak sartutako pasahitza gatzarekin hashatu eta konparatzen du. **PHP-a ez da aldatu** eta erabiltzaileen pasahitzak berdinak dira.
- Proba: behin-behineko erabiltzaile bat sortu (triggerrak hashatu zuen), weban login zuzena → `success`, okerra → `fail`, eta ezabatu.

![Pasahitzak hash-ekin eta login-a probatuta](irudiak/db-02e-pasahitzak.png)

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
| Triggerrak (bat baino gehiago) | 3., 2.5 eta 5. atalak: 9 trigger (historikoa, balidazioa eta pasahitzen hash-a) |
| Ataza automatizatuak | 6. atala: 2 gertaera + `ataza_loga` |
| Bistak | 2.3: `v_erabiltzaileak`, `v_iruzkinak` (konfigurazioa eta erabiltzaileak zehaztuta) |
| Erabiltzaileak eta baimenak (taldeak) | 2.1-2.2: rolak (`rola_irakurlea`, `rola_admin`), pribilegio minimoa (`intranet_web` = `EXECUTE`) |
| Zerbitzariari atzipena | 2.4: administratzailea LAN-etik bai (probatuta), kanpotik ez (probatuta) |
| Segurtasuna: pasahitzak | 2.5: SHA-256 + gatza, triggerrek automatikoki |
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
