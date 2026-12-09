# Web Aplikazioak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** intraneta, login-a, iruzkinak, babeskopiak eta GitHub.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Intraneta

- Helbidea: `https://192.168.71.240/intranet/`
- Egitura: `index.html`, `css/estiloa.css`, `js/app.js` ($.ajax) eta `PHP/` (login, getAll, insert).
- Datu-basea: `intranet_db` (erabiltzaileak, iruzkinak).

<!-- Argazkia: intranetaren orria (login eta iruzkinak). -->
![](irudiak/wae-01-intraneta.png)

---

## 2. Login-a eta iruzkinak

Erabiltzaileak: Luken, Enol, Asier. Saioa hasi ondoren iruzkinak irakurri eta idatzi daitezke.

<!-- Argazkia: saioa hasita eta iruzkin berri bat. -->
![](irudiak/wae-02-login.png)

---

## 3. Kanpo liburutegiak

jQuery zerbitzarian bertan dago (`js/jquery.min.js`, 87 KB), ez `code.jquery.com`-etik. Intranetak Interneterik gabe ere funtzionatzen du.

```bash
wget -qO js/jquery.min.js https://code.jquery.com/jquery-3.7.1.min.js
sed -i 's#https://code.jquery.com/jquery-3.7.1.min.js#js/jquery.min.js#' index.html
```

**`index.html`-k `js/jquery.min.js` kargatzen du (VM 111):**

![](irudiak/wae-03-jquery.png)

---

## 4. Segurtasun kopiak

Egunero 22:00: datu-basea + web fitxategiak → `/srv/sftp/babeskopiak` (7 egun gordeta).

**Babeskopiak VM 111-n: `intranet_db-*.sql` eta `intranet-web-*.tar.gz`, egunero 22:00:**

![](irudiak/wae-04-babeskopiak.png)

---

## 5. GitHub

Biltegia eta plangintza (**Projects → 2. erronka**), egoerekin (Todo / In progress / Done).

**GitHub Projects → 2. erronka (Board: Todo / In progress / Done):**

![](irudiak/wae-05-github.jpg)

---

## Laburpena

- [x] Intraneta HTML + CSS
- [x] Login-a
- [x] Iruzkinak erakusten dira
- [x] Segurtasun kopiak
- [x] GitHub bizirik
- [x] Kanpo liburutegien dependentzia kenduta

---

*TungTunning · 3. taldea · Web Aplikazioak*
