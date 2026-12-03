# Sistema Eragileak — Tung-Tuning

> **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** DFS, cron, Windows-eko atazak, DNS, urruneko sarbidea eta konfiantza-harremana.

---

## 1. DFS (karpeta banatuak)

- **Zerbitzaria:** Windows Server 2019 (VM 104, `192.168.71.251`), domeinua `3taldea.lan`.
- **Izen-espazioa:** `\\3taldea.lan\Partekatuak` → karpeta `Langileak` (`C:\Datuak\Langileak`).

<!-- Argazkia: DFS Management, izen-espazioa eta Langileak karpeta. -->
![](irudiak/sea-01-dfs.png)

---

## 2. Cron programazioak (Linux)

| Non | Noiz | Zer |
|-----|------|-----|
| VM 111 (intraneta) | egunero 22:00 | `intranet_db` + weba → `/srv/sftp/babeskopiak` |
| Proxmox nodoa | egunero 22:00 | `/etc/pve` + sarea → `/root/babeskopiak` |
| Proxmox nodoa | 30 minuturo | `ceph health` → log-a |

Erraz ikusteko: **Webmin** → System → Scheduled Cron Jobs.

<!-- Argazkia: crontab -l eta Webmin-eko Cron Jobs. -->
![](irudiak/sea-02-cron.png)

---

## 3. Windows-eko ataza programatuak

| Ataza | Noiz | Zer |
|-------|------|-----|
| `Babeskopia-Langileak` | egunero 22:30 | Langileak karpeta → ZIP `C:\Babeskopiak` |
| `Antibirusa-Eskaneoa` | egunero 23:00 | Windows Defender: eguneratu + eskaneo azkarra |

<!-- Argazkia: Task Scheduler bi atazekin (Last Run Result 0x0). -->
![](irudiak/sea-03-atazak.png)

---

## 4. DNS erregistroak

Zona `3taldea.lan`: `pfsense`, `proxmox1`, `proxmox2`, `mail` (A) · `intranet`, `glpi`, `webmin` (CNAME) · MX · birbidaltzailea `8.8.8.8` · zona berria `tungtuning.eus`.

<!-- Argazkia: DNS Manager eta nslookup intranet.3taldea.lan. -->
![](irudiak/sea-04-dns.png)

---

## 5. Urruneko sarbidea

- **Windows:** Urruneko mahaigaina (RDP) gaituta → `mstsc /v:192.168.71.251`
- **Linux:** SSH (`ssh admin3taldea@192.168.71.240`) eta Webmin (`:10000`)

<!-- Argazkia: RDP konexioa eta SSH saioa. -->
![](irudiak/sea-05-urrunekoa.png)

---

## 6. Konfiantza-harremana (enpresa berria)

Enpresak beste enpresa bat erosi du, bere domeinuarekin (`enpresa2.lan`). Bi domeinuak **konfiantza-harreman** batekin lotzen dira, langileek bi enpresetako baliabideak baimenekin erabiltzeko.

<!-- Argazkia: AD Domains and Trusts → Trusts. -->
![](irudiak/sea-06-trust.png)

---

## Laburpena

- [x] DFS sortuta eta egiaztatuta
- [x] Cron programazioak
- [x] Windows-eko programazioak (babeskopia + antibirusa)
- [x] DNS erregistroak
- [x] Urruneko sarbidea (RDP, SSH)
- [ ] Konfiantza-harremana

---

*Tung-Tuning · 3. taldea · Sistema Eragileak*
