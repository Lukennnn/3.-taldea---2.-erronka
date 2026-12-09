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

| | Enpresa 1 | Enpresa 2 |
|---|---|---|
| Zerbitzaria | VM 104 (`proxmox` nodoa) | VM 113 `ENPRESA2-DC` (`3taldea` nodoa) |
| Domeinua | `3taldea.lan` | `enpresa2.lan` (NetBIOS `ENPRESA2`) |
| IPa | 192.168.71.251 | 192.168.71.252 |

**Pausoak:**

1. VM 113-n baso berria sortu (AD DS eta DNS rolak instalatuta):
   ```powershell
   Install-ADDSForest -DomainName enpresa2.lan -DomainNetbiosName ENPRESA2 -InstallDns -Force
   ```
2. DNS: domeinu bakoitzak bestearen izenak ebazteko **birbidaltzaile baldintzatua**:
   ```powershell
   # VM 104 (3taldea.lan)
   Add-DnsServerConditionalForwarderZone -Name enpresa2.lan -MasterServers 192.168.71.252 -ReplicationScope Forest
   # VM 113 (enpresa2.lan)
   Add-DnsServerConditionalForwarderZone -Name 3taldea.lan -MasterServers 192.168.71.251 -ReplicationScope Forest
   ```
3. **Dominios y confianzas de Active Directory** → `3taldea.lan` → Propiedades → Confianzas → *Nueva confianza*: `enpresa2.lan`, **baso-konfiantza**, **bi norabidekoa**, bi domeinuetan sortuta (enpresa2-ren administratzailearen kredentzialekin), autentifikazioa baso osoan.
4. Egiaztatu: konfiantza berretsi (*Validar*) eta `nltest /domain_trusts`.

**3taldea.lan-eko DNSa: `enpresa2.lan` birbidaltzailea (192.168.71.252):**

![](irudiak/sea-06a-dns-birbidaltzailea.png)

**enpresa2.lan-eko DNSa: `3taldea.lan` birbidaltzailea, eta `intranet.3taldea.lan` ebazten du:**

![](irudiak/sea-06c-enpresa2-dns.png)

**Morroia amaituta: konfiantza sortu eta berretsi da bi aldeetan:**

![](irudiak/sea-06b-trust-morroia.png)

**3taldea.lan → Propiedades → Confianzas: `enpresa2.lan` irteerakoa eta sarrerakoa (Bosque, transitiboa):**

![](irudiak/sea-06-trust.png)

**Proba enpresa2-tik: `nltest /domain_trusts` eta `Get-ADTrust` → BiDirectional, ForestTransitive:**

![](irudiak/sea-06d-nltest.png)

---

## Laburpena

- [x] DFS sortuta eta egiaztatuta
- [x] Cron programazioak
- [x] Windows-eko programazioak (babeskopia + antibirusa)
- [x] DNS erregistroak
- [x] Urruneko sarbidea (RDP, SSH)
- [x] Konfiantza-harremana (3taldea.lan ↔ enpresa2.lan, baso-konfiantza bi norabidekoa)

---

*Tung-Tuning · 3. taldea · Sistema Eragileak*
