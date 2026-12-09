# Datu-baseak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** intranetaren datu-basea (MySQL) eta sentsoreen datu-basea (MongoDB).
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. Intranetaren datu-basea (MySQL)

- Zerbitzaria: VM 111. Datu-basea: `intranet_db`.
- Taulak: `erabiltzaileak`, `iruzkinak`.
- Webaren erabiltzailea: `intranet_web` (baimen mugatuak).

<!-- Argazkia: datu-basea eta taulak. -->
![](irudiak/db-01-mysql.png)

---

## 2. Erabiltzaileak, rolak eta bistak

<!-- Argazkia: erabiltzaileak, baimenak eta bistak. -->
![](irudiak/db-02-erabiltzaileak.png)

---

## 3. Prozedurak eta triggerrak

<!-- Argazkia: CRUD prozedurak eta taula historikoa. -->
![](irudiak/db-03-prozedurak.png)

---

## 4. MongoDB (sentsoreak)

VM 106 (`192.168.71.245`): MongoDB, Arduino sentsoreen datuetarako.

<!-- Argazkia: MongoDB Compass eta datuak. -->
![](irudiak/db-04-mongodb.png)

---

## Laburpena

- [x] Intranetaren datu-basea
- [ ] Erabiltzaileak, rolak eta bistak
- [ ] CRUD prozeduren bidez
- [ ] Triggerrak eta taula historikoak
- [ ] MongoDB martxan

---

*TungTunning · 3. taldea · Datu-baseak*
