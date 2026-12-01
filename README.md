# 3. taldea · 2. erronka · Tung-Tuning

## Egoera (2026-12-01)

| Zer | Egoera | Non |
|---|---|---|
| Proxmox klusterra (2 nodo: .215 eta .216) | Prozesuan | Makinak `proxmox` nodoan; failover proba falta |
| pfSense suebakia (WAN 192.168.71.240, LAN 192.168.1.1) | Eginda | VM 105 `pfsense-suebakia` |
| NAT: 443 → intraneta, 22 → SFTP, 8443 → WordPress (DMZ) | Eginda | `zerbitzariak/pfsense-*.php` |
| DMZ sarea (vmbr2, 192.168.20.0/24, DMZ → LAN blokeatuta) | Eginda | `zerbitzariak/pfsense-dmz.php` |
| Intraneta: HTML + CSS + login + iruzkinak + GLPI esteka | Eginda | `intranet/` · https://192.168.71.240/intranet/ |
| Intranetaren datu-basea (MySQL) | Eginda | `sql/intranet_db.sql` |
| HTTPS (ziurtagiri autosinatua, HTTP → HTTPS) | Eginda | Apache `default-ssl` |
| SFTP (OpenSSH, `sftp` taldea, /srv/sftp karpetak) | Eginda | VM 111 · 22 ataka |
| FTP anonimoa | Egiteke | |
| GLPI 12 (zerbitzarian, /glpi) | Prozesuan | Web instalatzailea amaitzeke · `zerbitzariak/glpi-*.sh` |
| WordPress DMZ-n (VM 112, 192.168.20.21) | Prozesuan | Instalatuta; 1. erronkako weba migratzeke · `zerbitzariak/wp-*.sh` |
| Segurtasun kopiak | Definituta | Politika: egunero inkrementala, astero osoa, hilero kanpoan (3-2-1) |
| MongoDB (Windows VM 106) | Prozesuan | Instalatuta; zerbitzu gisa konfiguratzeke |

## Makinak (Proxmox)

| ID | Izena | IP | Zerbitzuak |
|---|---|---|---|
| 105 | pfsense-suebakia | WAN 192.168.71.240 · LAN 192.168.1.1 · DMZ 192.168.20.254 | Suebakia, NAT |
| 111 | intranet-web-glpi-sftp | 192.168.1.22 | Apache + PHP + MySQL, HTTPS, intraneta, GLPI, SFTP |
| 112 | wordpress-dmz | 192.168.20.21 | WordPress (DMZ) |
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
