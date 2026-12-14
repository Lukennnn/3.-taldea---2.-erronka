# Hardwarea — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** CPD-a eta SAI, berreskuratze-irudiak, lizentziak eta ikusmen murriztuko langileen lanpostuak.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. CPD-a eta SAI-a

<!-- Argazkia: CPD-aren eskema eta SAI-a. -->
![](irudiak/hw-01-cpd.png)

---

## 2. Berreskuratze-irudiak

<!-- Argazkia: irudiak sortu eta gordeta. -->
![](irudiak/hw-02-irudiak.png)

---

## 3. Ekipoak, softwarea eta lizentziak

### GLPI (inbentarioa)

- GLPI 12: `https://192.168.71.240/glpi/` (VM 111). Intranetaren **GLPI** botoitik ere irekitzen da.
- **Entitateak:** `TungTunning` eta `ENPRESA2` (erositako enpresa).
- **Erabiltzaileak:**
  - AD-tik inportatuak (LDAP, `glpi-ldap` kontuarekin).
  - Lokalak: `asier`, `luken` eta `enol` (Super-Admin), intranetako pasahitz berarekin.
- **Taldeak:** IT, Finantzak, Arreta, Tailerra eta Marketin. Ekipo bakoitzak bere saila du, eta IT da talde teknikoa.
- **Inbentario automatikoa:**
  - **GLPI Agent 1.21** WServer-en instalatuta, astero (168 h).
  - Agenteak `glpi-agent` erabiltzailearekin autentifikatzen dira (*Basic auth*), ez edonork.

**Enpresaren ekipoak (simulazioa):** inbentario-fitxategiekin inportatuak (*Administrazioa → Inbentarioa → Importar desde archivo*), agente batek bidaliko balitu bezala.

| Saila | Ekipoak | SE |
|---|---|---|
| IT | TT-IT-01, TT-IT-02 | Windows 11 Pro / Ubuntu 24.04 |
| Finantzak | TT-FIN-01, TT-FIN-02 | Windows 11 Pro |
| Arreta (ikusmen murriztua) | TT-ARR-01, TT-ARR-02 (NVDA + ZoomText) | Windows 11 Pro |
| Tailerra | TT-TAL-01, TT-TAL-02 | Windows 10 Pro |
| Marketin | TT-MKT-01 | Windows 11 Pro |
| ENPRESA2 | E2-PC-01, E2-PC-02 | Windows 10 Pro |

**Ordenagailuak GLPI-n (WServer erreala + simulatutako ekipoak):**

![](irudiak/glpi-01-ordenagailuak.jpg)

**Agenteak (azken kontaktua eta `TungTunning` etiketa):**

![](irudiak/glpi-02-agenteak.jpg)

---

## 4. Ikusmen murriztuko langileen lanpostuak

<!-- Argazkia: lanpostuaren egokitzapena. -->
![](irudiak/hw-04-irisgarritasuna.png)

---

## Laburpena

- [ ] CPD-aren eskakizunak eta SAI-a
- [ ] Berreskuratze-irudiak
- [x] GLPI: ekipoak, taldeak, erabiltzaileak eta asteroko inbentarioa
- [ ] Lizentzien txostena
- [ ] Lanpostuen egokitzapena

---

*TungTunning · 3. taldea · Hardwarea*
