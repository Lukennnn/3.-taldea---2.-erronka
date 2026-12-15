# Web Aplikazioak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** intraneta, login-a, iruzkinak, GLPI-ra sarbidea, WordPress-en babeskopiak eta GitHub.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Intraneta

- Helbidea: `https://192.168.71.240/intranet/` (VM 111, LAN-en, pfSense-ren NAT bidez).
- Egitura: `index.html`, `css/estiloa.css`, `js/app.js` (`fetch()`) eta `PHP/` (login, getAll, insert, delete).
- Datu-basea: `intranet_db` (`erabiltzaileak`, `iruzkinak`).

| Orria | Zer dago |
|---|---|
| Login-a | Erabiltzailea eta pasahitza. Saioa hasi gabe ezin da beste orririk ikusi. |
| Hasiera | Ongi etorria (erabiltzailearen izenarekin) eta GLPI-ra joateko botoia. |
| Iruzkinak | Iruzkin guztiak (nork idatzi duen), iruzkin berria eta norberarenak ezabatzea. |
| Menua | Hasiera · Iruzkinak · GLPI · Irten (saioa hasita bakarrik). |

Orri guztiek diseinu bera dute (goiburu beltza logoarekin, kolore laranja `#ff4500`, oina).

### Nola erabili

1. `https://192.168.71.240/intranet/` ireki eta saioa hasi (luken, enol, asier).
2. **Hasiera**-n ongi etorria; **GLPI** botoiak GLPI irekitzen du.
3. **Iruzkinak**: testua idatzi → **Gorde**. Norberaren iruzkinek **Ezabatu** botoia dute.
4. **Irten**: saioa ixten du eta login-era itzultzen da.

**Login orria (TungTunning logoa, menua saioa hasi arte ezkutatuta):**

![](irudiak/wae-01-login.jpg)

**Kodea Visual Studio Code-n (karpeten egitura eta `index.html`):**

![](irudiak/wae-11-vsc-index.png)

Garapena `intranet-garapena` adarrean egin da eta *pull request* batekin bateratu da `main`-era (ikus 5. atala, PR #33).

---

## 2. Datuen ibilbidea

```
Nabigatzailea (index.html + app.js)
   │  fetch() POST  param = {"erabiltzailea","pasahitza"} (JSON)
   ▼
PHP/login  ──► CALL erabiltzailea_egiaztatu(izena, pasahitza) ──► {"msg":"success","data":[{id,izena}]}
PHP/getAll ──► CALL iruzkinak_lortu() ──► [{id,erabiltzaile_id,izena,testua,data}]
PHP/insert ──► CALL iruzkina_gehitu(erabiltzaile_id, testua) ──► lerroak
PHP/delete ──► CALL iruzkina_ezabatu(id, erabiltzaile_id) ──► lerroak
   │
   ▼
MySQL intranet_db (localhost, erabiltzailea intranet_web: EXECUTE bakarrik)
```

PHP guztiek egitura bera dute: PDO, *prepared statements* (SQL injekziorik ez), **prozedura biltegiratuak** (`CALL`) eta JSON erantzuna (`msg` + `data`). Prozedurak: ikus [Datu-baseak](5-datu-baseak.md).

**`js/app.js`: `eskaera()` funtzioak `fetch()` bidez bidaltzen dizkio datuak PHP-ri:**

![](irudiak/wae-12-vsc-app.png)

**`PHP/login/index.php`: PDO konexioa eta `CALL erabiltzailea_egiaztatu(...)`:**

![](irudiak/wae-13-vsc-login.png)

---

## 3. Iruzkinak eta haien kudeaketa

- Iruzkin guztiak datu-basetik irakurtzen dira, egilearen izenarekin (`getAll` → `iruzkinak_lortu()`, bi taulen JOIN-a prozeduraren barruan).
- Saioa hasitako edozein erabiltzailek iruzkin berria idatz dezake (`insert` → `iruzkina_gehitu()`). Iruzkin hutsa edo 1000 karaktere baino luzeagoa trigger batek ukatzen du.
- **Ezabatu:** botoia norberaren iruzkinetan bakarrik agertzen da, eta zerbitzarian ere egiaztatzen da: `iruzkina_ezabatu(id, erabiltzaile_id)` prozedurak `WHERE id = p_id AND erabiltzaile_id = p_erabiltzaile_id` erabiltzen du.

> **Baimena (pribilegio minimoa):** `intranet_web` erabiltzaileak `EXECUTE` baimena bakarrik du; ezin du tauletan zuzenean irakurri, idatzi edo ezabatu.

**Iruzkinen orria: norberaren iruzkinetan Ezabatu botoia:**

![](irudiak/wae-02-iruzkinak.png)

**`PHP/delete/index.php`: `CALL iruzkina_ezabatu(...)`, iruzkina bere egileak bakarrik ezaba dezake:**

![](irudiak/wae-14-vsc-delete.png)

---

## 4. Segurtasun kopiak

### Intraneta

Egunero 22:00 (cron): datu-basea + web fitxategiak → `/srv/sftp/babeskopiak` (7 egun gordeta).

**Babeskopiak VM 111-n: `intranet_db-*.sql` eta `intranet-web-*.tar.gz`:**

![](irudiak/wae-04-babeskopiak.png)

### WordPress (bi sistema)

| Sistema | Zer | Noiz / non |
|---|---|---|
| **UpdraftPlus** (plugina) | Datu-basea, pluginak, gaiak, igoerak | WordPress-en panelatik |
| **vzdump** (Proxmox) | VM 112 osoa (snapshot) | Egunero 02:00 → NAS |

**Berreskuratu:**
- UpdraftPlus: *Ezarpenak → UpdraftPlus → Existing backups → Restore* → zer berreskuratu aukeratu (DB, plugins, themes, uploads).
- vzdump: Proxmox → `nas` biltegia → *Backups* → VM 112-ren kopia → **Restore** (edo `qmrestore`).

**UpdraftPlus: babeskopia eginda:**

![](irudiak/sz-07-updraftplus.png)

**Kopia zerbitzari partekatuan:** UpdraftPlus-en 5 fitxategiak (db, plugins, themes, uploads, others) WServer-eko `Langileak\IT\WordPress-babeskopiak` karpetara kopiatu dira, SSH bidez (`scp`). DMZtik barne-sarera beste sarbiderik ez dago.

![](irudiak/wae-08-babeskopia-wserver.jpg)

**Berreskuratze proba:** kopiaren ondoren proba-sarrera bat sortu da, eta *Restore → Database* egin da. Berreskuratu ondoren proba-sarrera ez dago (0), beraz datu-basea kopiaren unera itzuli da.

![](irudiak/wae-09-restore-ondo.jpg)

![](irudiak/wae-10-restore-egiaztatu.jpg)

---

## 5. GitHub

- Biltegia: intraneta `intranet/` karpetan; garapena **`intranet-garapena`** adarrean, eta *Pull Request* bidez `main`-era.
- Plangintza: **Projects → 2. erronka**, egoerekin (Todo / In progress / Done) eta egunero eguneratuta.

**`intranet-garapena` adarreko commit-ak, PR #33-n `main`-era bateratzeko:**

![](irudiak/wae-06-pr.jpg)

**GitHub Projects → 2. erronka:**

![](irudiak/wae-05-github.jpg)

---

## Laburpena

- [x] Intraneta: login-a, hasiera, GLPI, iruzkinak eta menua
- [x] Iruzkinak irakurri, idatzi eta norberarenak ezabatu
- [x] GLPI-ra sarbidea intranetetik + datuen ibilbidea
- [x] Babeskopiak (intraneta + WordPress, bi sistema)
- [x] GitHub (adarra + Projects)
- [x] Datu-basea prozeduren bidez bakarrik (`CALL`, `intranet_web` = `EXECUTE`)

---

*TungTunning · 3. taldea · Web Aplikazioak*
