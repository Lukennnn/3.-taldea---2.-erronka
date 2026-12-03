# 3. taldea · 2. erronka · Tung-Tuning

## Egoera (2026-12-03, arratsaldea)

| Zer | Egoera | Non |
|---|---|---|
| Proxmox klusterra (2 nodo: .215 eta .216) | Prozesuan | Makinak `proxmox` nodoan; failover proba falta |
| Ceph (bi nodoak, 10.10.20.x, `ceph-pool`) | Eginda | HEALTH_OK · [dokumentazioa](dokumentazioa/README.md#2-proxmox-klusterra-eta-ceph) |
| pfSense suebakia (WAN 192.168.71.240, LAN 192.168.1.1) | Eginda | VM 105 `pfsense-suebakia` |
| NAT: 443 → intraneta, 22 → SFTP, 10000 → Webmin, 8443 → WordPress (DMZ) | Eginda | `zerbitzariak/pfsense-*.php` |
| DMZ sarea (vmbr2, 192.168.20.0/24, DMZ → LAN blokeatuta) | Eginda | `zerbitzariak/pfsense-dmz.php` |
| Intraneta: HTML + CSS + login + iruzkinak + GLPI esteka | Eginda | `intranet/` · https://192.168.71.240/intranet/ |
| Intranetaren datu-basea (MySQL) | Eginda | `sql/intranet_db.sql` |
| HTTPS (ziurtagiri autosinatua, HTTP → HTTPS) | Eginda | Apache `default-ssl` |
| SFTP (OpenSSH, `sftp` taldea, /srv/sftp karpetak) | Eginda | VM 111 · 22 ataka |
| Telelanerako VPNa (pfSense IPsec IKEv2, asier/luken/enol) | Prozesuan | Eginda eta aplikatuta; etxetik sartzeko ikastetxeak UDP 500/4500 → 192.168.71.240 ireki behar ditu · [dokumentazioa/vpn](dokumentazioa/vpn/README.md) |
| Proxmox babeskopiak (vzdump, igandero 105/111/112) | Eginda | Datacenter → Backup |
| DNS erregistroak (A, CNAME, MX, tungtuning.eus) eta RDP | Eginda | Windows Server (VM 104) |
| IDS (Suricata pfSense-n) | Prozesuan | Instalatuta, WAN-en konfiguratzeke |
| jQuery lokalean (WAE KP2) | Prozesuan | `dokumentazioa/konponketak/jquery.sh` |
| Konfiantza-harremana (2. enpresa, enpresa2.lan) | Egiteke | 3taldea nodoan bigarren DC-a |
| HA + failover proba, RAID | Egiteke | |
| FTP anonimoa | Egiteke | |
| GLPI 12 (zerbitzarian, /glpi) | Prozesuan | Web instalatzailea amaitzeke · `zerbitzariak/glpi-*.sh` |
| WordPress DMZ-n (VM 112, 192.168.20.21) | Prozesuan | Instalatuta; 1. erronkako weba migratzeke · `zerbitzariak/wp-*.sh` |
| Segurtasun kopiak (cron, VM 111) | Eginda | Egunero 22:00: `intranet_db` + weba → `/srv/sftp/babeskopiak` |
| Webmin (cron-a web bidez) | Eginda | https://192.168.71.240:10000 |
| DFS (`\\3taldea.lan\Partekatuak`) | Eginda | VM 104 Windows Server |
| Windows ataza programatuak (babeskopia 22:30, antibirusa 23:00) | Eginda | VM 104 · Programador de tareas |
| SEA 1. kontrol-puntua | Eginda | [dokumentazioa/SEA-KP1.md](dokumentazioa/SEA-KP1.md) |
| MongoDB (Windows VM 106) | Prozesuan | Instalatuta; zerbitzu gisa konfiguratzeke |

## Makinak (Proxmox)

| ID | Izena | IP | Zerbitzuak |
|---|---|---|---|
| 105 | pfsense-suebakia | WAN 192.168.71.240 · LAN 192.168.1.1 · DMZ 192.168.20.254 | Suebakia, NAT |
| 111 | intranet-web-glpi-sftp | 192.168.1.22 | Apache + PHP + MySQL, HTTPS, intraneta, GLPI, SFTP, cron, Webmin |
| 112 | wordpress-dmz | 192.168.20.21 | WordPress (DMZ) |
| 104 | WServer | 192.168.71.251 | Windows Server 2019: AD, DNS, DHCP, DFS, atazak |
| 106 | windows-mongodb | 192.168.71.245 | MongoDB |

## Intraneta

```
intranet/
├── index.html
├── logo.png
├── css/estiloa.css
├── js/app.js
└── PHP/
    ├── login/index.php
    ├── getAll/index.php
    └── insert/index.php
```

PHP fitxategietako `$pass` zerbitzarian bakarrik dago (ez da GitHub-era igotzen).

## Dokumentazioa

- [Dokumentazio teknikoa](dokumentazioa/README.md)
- [SEA 1. kontrol-puntua](dokumentazioa/SEA-KP1.md)
- [Telelanerako VPNa](dokumentazioa/vpn/README.md)
- Gida errazak: [Orokorra](dokumentazioa/Dokumentazio_Orokorra.docx) · [Proxmox](dokumentazioa/Proxmox_Gida.docx) · [KP1](dokumentazioa/KP1_Gida.docx) · [KP2](dokumentazioa/KP2_Gida.docx)
- [Konponketak eta ebidentziak](dokumentazioa/Konponketak_2026-12-03.docx)
- [Sare-eskema](dokumentazioa/sare-eskema.png)
- [Egunerokoa (Word)](dokumentazioa/Erronka_2_Egunerokoa.docx) · [Gaurko laburpena (Word)](dokumentazioa/SEA_Egindakoa_2026-12-02.docx)
