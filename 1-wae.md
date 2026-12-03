# Web Aplikazioak — Tung-Tuning

> **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** intraneta, login-a, iruzkinak, babeskopiak eta GitHub.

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

jQuery zerbitzarian bertan (`js/jquery.min.js`), ez Internetetik.

<!-- Argazkia: index.html eta js karpeta. -->
![](irudiak/wae-03-jquery.png)

---

## 4. Segurtasun kopiak

Egunero 22:00: datu-basea + web fitxategiak → `/srv/sftp/babeskopiak` (7 egun gordeta).

<!-- Argazkia: babeskopien fitxategiak. -->
![](irudiak/wae-04-babeskopiak.png)

---

## 5. GitHub

Biltegia eta plangintza (**Projects → 2. erronka**), egoerekin (Todo / In progress / Done).

<!-- Argazkia: GitHub Projects taula. -->
![](irudiak/wae-05-github.png)

---

## Laburpena

- [x] Intraneta HTML + CSS
- [x] Login-a
- [x] Iruzkinak erakusten dira
- [x] Segurtasun kopiak
- [x] GitHub bizirik
- [ ] Kanpo liburutegien dependentzia kenduta

---

*Tung-Tuning · 3. taldea · Web Aplikazioak*
