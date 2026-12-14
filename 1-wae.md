# Web Aplikazioak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** intraneta, login-a, iruzkinak, kanpo liburutegiak, WordPress-en babeskopiak eta GitHub.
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

Garapena `intranet-garapena` adarrean egin da eta *pull request* batekin bateratu da `main`-era (ikus 6. atala, PR #33).

---

## 2. Datuen ibilbidea

```
Nabigatzailea (index.html + app.js)
   │  fetch() POST  param = {"erabiltzailea","pasahitza"} (JSON)
   ▼
PHP/login  ──► SELECT erabiltzaileak ──► {"msg":"success","data":[{id,izena}]}
PHP/getAll ──► SELECT iruzkinak + erabiltzaileak ──► [{id,erabiltzaile_id,izena,testua}]
PHP/insert ──► INSERT iruzkinak (erabiltzaile_id, testua)
PHP/delete ──► DELETE iruzkinak WHERE id AND erabiltzaile_id
   │
   ▼
MySQL intranet_db (localhost, erabiltzailea intranet_web)
```

PHP guztiek egitura bera dute: PDO, *prepared statements* (SQL injekziorik ez) eta JSON erantzuna (`msg` + `data`).

---

## 3. Iruzkinak eta haien kudeaketa

- Iruzkin guztiak datu-basetik irakurtzen dira, egilearen izenarekin (`getAll`, bi taulen JOIN-a).
- Saioa hasitako edozein erabiltzailek iruzkin berria idatz dezake (`insert`).
- **Ezabatu:** botoia norberaren iruzkinetan bakarrik agertzen da, eta zerbitzarian ere egiaztatzen da: `DELETE ... WHERE id = :id AND erabiltzaile_id = :erabiltzaile_id`.

**Modu hobea:** orain `erabiltzaile_id` nabigatzailetik bidaltzen da, eta norbaitek alda lezake. Hobea litzateke PHP **saioa** (`session_start()`, `$_SESSION['id']`) login-ean gordetzea eta delete/insert-ek hortik hartzea; gainera *administratzaile* rol bat, edozein iruzkin ezabatu ahal izateko.

> **Baimena:** `intranet_web` erabiltzaileak `DELETE` baimena du iruzkinen taulan bakarrik (`GRANT DELETE ON intranet_db.iruzkinak TO 'intranet_web'@'localhost'`).

**Iruzkinen orria: norberaren iruzkinetan Ezabatu botoia:**

![](irudiak/wae-02-iruzkinak.png)

---

## 4. Kanpo liburutegiak

Intranetak **ez du kanpo liburutegirik** behar: jQuery kendu da eta `$.ajax`-en ordez nabigatzailearen **`fetch()`** funtzioa erabiltzen da (`eskaera()` funtzioa `js/app.js`-n). Egitura bera mantendu da (POST `param` JSON, PHP erantzuna JSON).

```js
fetch(url, { method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ param: JSON.stringify(paramData) }) })
  .then(r => r.json()).then(funtzioa);
```

---

## 5. Segurtasun kopiak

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

---

## 6. GitHub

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
- [x] Kanpo liburutegien dependentzia kenduta + datuen ibilbidea
- [x] Babeskopiak (intraneta + WordPress, bi sistema)
- [x] GitHub (adarra + Projects)
- [ ] Pasahitzak hash-ekin (datu-baseko aldaketa, DBKS)

---

*TungTunning · 3. taldea · Web Aplikazioak*
