# SEA — 1. kontrol-puntua (DFS, Cron, Windows ataza programatuak)

**Data:** 2026-12-02 · **Taldea:** 3. taldea (Tung-Tuning)

## 1. DFS (Distributed File System)

- **Zerbitzaria:** VM 104 · Windows Server 2019 · domeinu-kontrolatzailea `3taldea.lan` (`192.168.71.251`)
- **Instalatutako rolak:** `FS-DFS-Namespace` eta `FS-DFS-Replication` (kudeaketa-tresnekin)
- **Izen-espazioa (domeinukoa, DomainV2):** `\\3taldea.lan\Partekatuak`
  - Erroa: `C:\DFSRoots\Partekatuak` (partekatua: `Partekatuak`)
- **Karpeta:** `\\3taldea.lan\Partekatuak\Langileak` → `\\<zerbitzaria>\Langileak` (`C:\Datuak\Langileak`)

Erabilitako komandoak (PowerShell, Administratzaile gisa):

```powershell
Install-WindowsFeature FS-DFS-Namespace,FS-DFS-Replication -IncludeManagementTools
mkdir C:\DFSRoots\Partekatuak, C:\Datuak\Langileak
New-SmbShare -Name Partekatuak -Path C:\DFSRoots\Partekatuak -FullAccess Todos
New-SmbShare -Name Langileak   -Path C:\Datuak\Langileak     -FullAccess Todos
New-DfsnRoot   -Path \\3taldea.lan\Partekatuak -TargetPath \\$env:COMPUTERNAME\Partekatuak -Type DomainV2
New-DfsnFolder -Path \\3taldea.lan\Partekatuak\Langileak -TargetPath \\$env:COMPUTERNAME\Langileak
```

**Egiaztapena:**

```powershell
Get-DfsnRoot
Get-DfsnFolder -Path \\3taldea.lan\Partekatuak\*
"proba" | Out-File \\3taldea.lan\Partekatuak\Langileak\proba.txt
Test-Path C:\Datuak\Langileak\proba.txt     # True
```

Emaitza (2026-12-02 09:17):

```
Path                       State
\\3taldea.lan\Partekatuak  Online
\\3taldea.lan\Partekatuak\Langileak  Online
C:\Datuak\Langileak\proba.txt   (DFS bidez idatzia, 16 byte)
```

DFS bidez idatzitako fitxategia zerbitzariaren benetako karpetan agertzen da → izen-espazioa ondo dabil.

## 2. Cron programazioak (Linux)

- **Makina:** Proxmox nodoa `proxmox` (`192.168.71.215`), `root` erabiltzailearen crontab-a
- **Scriptak:** `/root/scripts/`

| Noiz | Scripta | Zer egiten du |
|---|---|---|
| `0 22 * * *` (egunero 22:00) | `babeskopia.sh` | `/etc/pve`, `/etc/network/interfaces` eta `/etc/hosts` konprimitu → `/root/babeskopiak/pve-konfig-DATA.tar.gz`. 7 egun baino zaharragoak ezabatu. Log-a: `/var/log/babeskopia.log` |
| `*/30 * * * *` (30 minuturo) | `ceph-egoera.sh` | Ceph klusterraren egoera (`ceph health`) gorde → `/var/log/ceph-egoera.log` |

`babeskopia.sh`:

```bash
#!/bin/bash
D=$(date +%Y%m%d-%H%M)
tar -czf /root/babeskopiak/pve-konfig-$D.tar.gz /etc/pve /etc/network/interfaces /etc/hosts 2>/dev/null
find /root/babeskopiak -name 'pve-konfig-*.tar.gz' -mtime +7 -delete
echo "$(date '+%F %T') babeskopia OK: pve-konfig-$D.tar.gz" >> /var/log/babeskopia.log
```

`ceph-egoera.sh`:

```bash
#!/bin/bash
echo "$(date '+%F %T') $(ceph health 2>&1)" >> /var/log/ceph-egoera.log
```

**Egiaztapena** (`crontab -l`, scriptak eskuz behin exekutatuta):

```
0 22 * * * /root/scripts/babeskopia.sh
*/30 * * * * /root/scripts/ceph-egoera.sh

-rw-r--r-- 1 root root 23K Dec  2 09:08 pve-konfig-20261202-0908.tar.gz
2026-12-02 09:08:56 babeskopia OK: pve-konfig-20261202-0908.tar.gz
2026-12-02 09:08:56 HEALTH_OK
cron: active
```

### 2.b Intraneteko zerbitzariko babeskopia (VM 111, Ubuntu)

- **Makina:** VM 111 `intranet-web-glpi-sftp` · `192.168.1.22` · `root`-en crontab-a
- **Noiz:** `0 22 * * *` (egunero 22:00)
- **Scripta:** `/root/scripts/babeskopia-intranet.sh`
- **Zer:** `intranet_db` datu-basea (`mysqldump`) + intranetaren web-fitxategiak (`/var/www/html/intranet`, `tar.gz`) → `/srv/sftp/babeskopiak/` (SFTP bidez deskargagarriak). 7 egun baino zaharragoak ezabatu. Log-a: `/var/log/babeskopia-intranet.log`

```bash
#!/bin/bash
D=$(date +%Y%m%d-%H%M)
B=/srv/sftp/babeskopiak
mysqldump --single-transaction --routines intranet_db > $B/intranet_db-$D.sql
tar -czf $B/intranet-web-$D.tar.gz -C /var/www/html intranet
find $B -name 'intranet_db-*.sql' -mtime +7 -delete
find $B -name 'intranet-web-*.tar.gz' -mtime +7 -delete
echo "$(date '+%F %T') babeskopia OK: intranet_db-$D.sql intranet-web-$D.tar.gz" >> /var/log/babeskopia-intranet.log
```

Egiaztapena:

```
0 22 * * * /root/scripts/babeskopia-intranet.sh
-rw-r--r-- 1 root sftp 3.7K Dec  2 09:12 intranet-web-20261202-0912.tar.gz
-rw-r--r-- 1 root sftp 6.7K Dec  2 09:12 intranet_db-20261202-0912.sql
2026-12-02 09:12:49 babeskopia OK: intranet_db-20261202-0912.sql intranet-web-20261202-0912.tar.gz
```

### 2.c Webmin (cron-a web bidez kudeatzeko)

- **Makina:** VM 111 · Webmin 2.600 (repositorio ofiziala, `apt install webmin`)
- **Helbidea:** `https://192.168.1.22:10000` (LAN) edo `https://192.168.71.240:10000` (kanpotik, pfSense NAT WAN:10000 → 192.168.1.22:10000 "Intranet Webmin") → *System → Scheduled Cron Jobs*
- Saioa: `admin3taldea` (sudo baimenekin)

## 3. Windows ataza programatuak

### 3.a Antibirusa (Windows Defender)

- **Makina:** VM 104 · Windows Server 2019 · Windows Defender aktibo (denbora errealeko babesa: True)
- **Ataza:** `Antibirusa-Eskaneoa` · egunero 23:00 · `SYSTEM`
- **Scripta:** `C:\Scripts\antibirusa.ps1` → sinadurak eguneratu + eskaneo azkarra + log-a `C:\Scripts\antibirusa.log`

```powershell
Update-MpSignature -EA SilentlyContinue; Start-MpScan -ScanType QuickScan
"$(Get-Date -f s) eskaneoa OK, mehatxuak: $(@(Get-MpThreatDetection).Count)" | Add-Content C:\Scripts\antibirusa.log
```

Egiaztapena:

```
LastRunTime    : 02/12/2026 10:08:08
LastTaskResult : 0
NextRunTime    : 02/12/2026 23:00:00
2026-12-02T10:11:18 eskaneoa OK, mehatxuak: 0
```

### 3.b Babeskopia

- **Makina:** VM 104 · Windows Server 2019
- **Ataza:** `Babeskopia-Langileak` (Task Scheduler, `SYSTEM` kontuarekin)
- **Noiz:** egunero 22:30
- **Zer:** `C:\Scripts\babeskopia.ps1` → `C:\Datuak\Langileak` karpeta (DFS-ko `Langileak` karpeta) ZIP batean gorde `C:\Babeskopiak\Langileak-DATA.zip`-n. Log-a: `C:\Babeskopiak\babeskopia.log`

`C:\Scripts\babeskopia.ps1`:

```powershell
$d=Get-Date -f yyyyMMdd-HHmm
Compress-Archive C:\Datuak\Langileak\* "C:\Babeskopiak\Langileak-$d.zip" -Force
"$(Get-Date -f s) babeskopia OK Langileak-$d.zip" | Add-Content C:\Babeskopiak\babeskopia.log
```

Ataza sortzeko:

```powershell
$a = New-ScheduledTaskAction -Execute powershell.exe -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\Scripts\babeskopia.ps1"
$t = New-ScheduledTaskTrigger -Daily -At 22:30
Register-ScheduledTask -TaskName Babeskopia-Langileak -Action $a -Trigger $t -User SYSTEM -RunLevel Highest
```

**Egiaztapena:**

```powershell
Start-ScheduledTask Babeskopia-Langileak
Get-ScheduledTaskInfo Babeskopia-Langileak   # LastTaskResult = 0
Get-ChildItem C:\Babeskopiak                 # Langileak-DATA.zip + babeskopia.log
```

Emaitza:

```
LastRunTime    : 02/12/2026 9:18:18
LastTaskResult : 0
NextRunTime    : 02/12/2026 22:30:30

C:\Babeskopiak\babeskopia.log
C:\Babeskopiak\Langileak-20261202-0918.zip
2026-12-02T09:18:56 babeskopia OK Langileak-20261202-0918.zip
```

## 4. Laburpena

| Puntua | Egoera |
|---|---|
| 1. DFS sortuta eta egiaztatuta | ✅ |
| 2. Cron programazioak eginda eta egiaztatuta | ✅ |
| 3. Windowseko programazioak eginda eta konprobatuta | ✅ |
| 4. Egindakoa dokumentatuta | ✅ (dokumentu hau) |
