# Sistema Eragileak — TungTunning

> **Enpresa:** TungTunning (tuning tailerra) · **Taldea:** 3. taldea · **Erronka:** 2.
> **Edukia:** DFS, cron, Windows-eko atazak, DNS, urruneko sarbidea eta konfiantza-harremana.
> **Araua:** egin, dokumentatu eta justifikatu; dokumentazioak benetako konfigurazioarekin bat etorri behar du.

---

## 1. DFS (karpeta banatuak)

- **Zerbitzaria:** Windows Server 2019 (VM 104, `192.168.71.251`), domeinua `3taldea.lan`.
- **Izen-espazioa:** `\\3taldea.lan\Partekatuak` → karpeta `Langileak` (`C:\Datuak\Langileak`).

**Justifikazioa:** domeinuko izen-espazioa (Domain V2) erabiltzean, langileek bide bakarra ikusten dute (`\\3taldea.lan\...`) zerbitzaria zein den jakin gabe; zerbitzari berri bat gehitzean bidea ez da aldatzen.

**Izen-espazioa (Domain V2) eta `Langileak` karpeta Online; proba: `dir \\3taldea.lan\Partekatuak\Langileak`:**

![](irudiak/sea-01-dfs.jpg)

### Karpetak bi zerbitzaritan, bikoiztu gabe

Izen-espazio berak bi zerbitzaritako karpetak biltzen ditu. Datu bakoitza bere zerbitzarian bakarrik dago, ez da kopiatzen.

| Izen-espazioko karpeta | Benetako kokapena (zerbitzaria) |
|---|---|
| `\\3taldea.lan\Partekatuak\Langileak` | `\\WIN-7TJ3LOE34DG\Langileak` (VM 104, 3taldea.lan) |
| `\\3taldea.lan\Partekatuak\Enpresa2-Partekatua` | `\\ENPRESA2-DC\Partekatua` (VM 113, enpresa2.lan) |

```powershell
New-DfsnFolder -Path '\\3taldea.lan\Partekatuak\Enpresa2-Partekatua' -TargetPath '\\ENPRESA2-DC\Partekatua'
```

**Bi helburuak `Online` eta `dir \\3taldea.lan\Partekatuak`-ek biak erakusten ditu:**

![](irudiak/sea-17-dfs-bi-zerbitzari.png)

### Baimenak eta sarbide automatikoa

Saila bakoitzak bere karpeta du, herentzia kenduta eta bere taldearentzat bakarrik:

| Karpeta | Nork (Modify) |
|---|---|
| `ARRETA` / `IT` / `MARKETIN` / `TAILERRA` | `3TALDEA\` sail bereko taldea |
| `Enpresa2` | `ENPRESA2\G_Langileak` (konfiantzaren bidez) |

```powershell
'ARRETA','IT','MARKETIN','TAILERRA' | % { icacls "C:\Datuak\Langileak\$_" /inheritance:r /grant 'Administradores:(OI)(CI)F' "3TALDEA\$($_):(OI)(CI)M" }
```

**Sarbide automatikoa:** `NETLOGON\mapatu.bat` (`net use L: \\3taldea.lan\Partekatuak\Langileak`) saioa hastean exekutatzen da; `tuning` OU-ko erabiltzaile guztiei esleitu zaie pipe batekin:

```powershell
Get-ADUser -Filter * -SearchBase 'OU=tuning,DC=3taldea,DC=lan' | ? SamAccountName -ne 'vpn-ldap' | Set-ADUser -ScriptPath mapatu.bat
```

**GPO bidez ere bai:**
- GPO-a: `Unitateak-mapatu`, `tuning` UOari lotuta.
- Konfigurazioa: *User Configuration → Preferences → Drive Maps*, `L:` → `\\3taldea.lan\Partekatuak\Langileak` (ekintza *Update*, "Langileak" etiketarekin).
- Lehentasuna: domeinu osoko `Mapeo` GPO zaharrak (1. erronka) baino lehentasun handiagoa du, UOari lotuta dagoelako.

**`Unitateak-mapatu` GPO-a sortuta eta `tuning` UOari lotuta (`Get-GPOReport`):**

![](irudiak/sea-16-gpo-unitatea.png)

**Erabiltzailearen Propiedades → Perfil: saio-hasierako scripta `mapatu.bat`:**

![](irudiak/sea-09-mapatu.png)

**AD kontsultak iragazki eta pipe-ekin (aktibo dauden erabiltzaileak eta talde bakoitzeko kideak):**

```powershell
Get-ADUser -Filter 'Enabled -eq $true' -SearchBase 'OU=tuning,DC=3taldea,DC=lan' -Properties ScriptPath | Where-Object SamAccountName -ne 'vpn-ldap' | Sort-Object Name | Format-Table Name,SamAccountName,ScriptPath
Get-ADGroup -Filter * -SearchBase 'OU=tuning,DC=3taldea,DC=lan' | ForEach-Object { $_.Name + ': ' + ((Get-ADGroupMember $_ | Select-Object -ExpandProperty SamAccountName) -join ', ') }
```

![](irudiak/sea-08-ad-iragazkiak.jpg)

---

## 2. Cron programazioak (Linux)

| Non | Noiz | Zer |
|-----|------|-----|
| VM 111 (intraneta) | egunero 22:00 | `intranet_db` (errutinak, triggerrak eta gertaerak barne) + weba → `/srv/sftp/babeskopiak` |
| `proxmox` nodoa | egunero 22:00 | `/etc/pve` + sarea → `/root/babeskopiak` (`babeskopia.sh`) |
| `proxmox` nodoa | 30 minuturo | `ceph health` → log-a (`ceph-egoera.sh`) |
| VM 111 (intraneta) | egunero 03:00 | antirootkit: `chkrootkit` → `/var/log/antirootkit.log` (`antirootkit.sh`) |
| VM 111 (intraneta) | igandero 04:00 | eguneraketak: `apt-get update && upgrade` (`eguneratu.sh`) |

Erraz ikusteko: **Webmin** → System → Scheduled Cron Jobs.

**`proxmox` nodoko `crontab -l` eta sortutako babeskopiak (egunero 22:00):**

![](irudiak/sea-02-cron.png)

**VM 111-ko cron-aren emaitza: datu-basea + weba egunero `/srv/sftp/babeskopiak`-en:**

![](irudiak/wae-04-babeskopiak.png)

**VM 111-ko segurtasun-cron-ak (`/etc/cron.d/segurtasuna`) eta antirootkit-aren lehen exekuzioa:**

![](irudiak/sea-10-antirootkit.jpg)

Bi script-ek log-ean idazten dute **zer** exekutatu den eta **noiz** (hasiera eta amaiera `date`-rekin): `/var/log/antirootkit.log` eta `/var/log/eguneratu.log`.

```bash
# /usr/local/bin/antirootkit.sh
echo "=== $(date) antirootkit hasi ===" >> /var/log/antirootkit.log
chkrootkit >> /var/log/antirootkit.log 2>&1
echo "=== $(date) antirootkit amaitu ===" >> /var/log/antirootkit.log
# /usr/local/bin/eguneratu.sh
{ echo "=== $(date) eguneraketa hasi ==="; apt-get update; apt-get -y upgrade; echo "=== $(date) eguneraketa amaitu ==="; } >> /var/log/eguneratu.log 2>&1
```

![](irudiak/sea-13-cron-loga.png)

> `basename`, `date`, `dirname`, `echo` eta `env` "INFECTED" ateratzen dira, baina **positibo faltsua** da: Ubuntu 26.04-n komando horiek Rust-eko `rust-coreutils` paketekoak dira, eta `dpkg --verify`-ek ez du aldaketarik aurkitzen (fitxategiak paketearen jatorrizkoak dira).

---

## 3. Windows-eko ataza programatuak

| Ataza | Noiz | Zer |
|-------|------|-----|
| `Babeskopia-Langileak` | egunero 22:30 | Langileak karpeta → ZIP `C:\Babeskopiak` |
| `Antibirusa-Eskaneoa` | egunero 23:00 | Windows Defender: eguneratu + eskaneo azkarra |

**Proba: `Start-ScheduledTask` → bi atazak `LastTaskResult 0` eta ZIP berria `C:\Babeskopiak`-en:**

![](irudiak/sea-03-atazak.jpg)

---

## 4. DNS erregistroak

Zona `3taldea.lan`: `pfsense`, `proxmox1`, `proxmox2`, `mail`, `jitsi` (A) · `intranet`, `webmin`, `glpi`, `wordpress` (CNAME → pfsense, zerbitzu guztiak pfSense-ren NAT bidez argitaratuta daudelako) · MX · birbidaltzailea `8.8.8.8` · zona berria `tungtuning.eus`.

**Zonako erregistroak eta proba `nslookup intranet.3taldea.lan`:**

![](irudiak/sea-04-dns.jpg)

---

## 5. Urruneko sarbidea

**Zergatik:** administratzaileak edozein ekipotatik kudeatu behar ditu AD zerbitzaria eta Linux zerbitzaria, zerbitzari-gelara joan gabe; denbora aurrezten da eta arazoei azkarrago erantzuten zaie.

| Sistema | Tresna | Mota | Justifikazioa |
|---|---|---|---|
| Windows (VM 104) | Urruneko mahaigaina (RDP, 3389) | Sistemak berak dakarrena | Windows Server-ek dakar, ez da ezer instalatu behar; saio grafiko osoa (AD, DFS, DNS kontsolak). Trafikoa TLS bidez zifratuta |
| Linux (VM 111) | SSH (22) | Instalatua (`openssh-server`) | Komando-lerroa, trafiko guztia zifratuta |
| Linux (VM 111) | Webmin (10000, HTTPS) | Instalatua | Nabigatzailetik kudeaketa grafikoa (cron-ak, zerbitzuak, erabiltzaileak) |
| Windows bezeroa (VM 107) → AD | RSAT ("Active Directory erabiltzaileak eta ordenagailuak") | Instalatua (Windows-en aukerako ezaugarria) | Administratzaileak bere bezerotik kudeatzen ditu erabiltzaileak, taldeak eta UOak, zerbitzarian saioa hasi gabe |

Probak sistema desberdinen artean: Windows-eko PCtik → Linux (SSH eta Webmin) eta Windows-eko PCtik → Windows Server (RDP).

- **Windows:** Urruneko mahaigaina (RDP) gaituta → `mstsc /v:192.168.71.251`
- **Linux:** SSH (`ssh admin3taldea@192.168.71.240`) eta Webmin (`:10000`)

**RDP gaituta (`fDenyTSConnections = 0`), suebakiko arauak aktibo eta proba: 3389 (RDP), 22 (SSH) eta 10000 (Webmin) erantzuten dute:**

![](irudiak/sea-05-urrunekoa.jpg)

**RSAT Windows bezero batean (Windows2, VM 107, domeinuan sartuta):**

```powershell
Get-WindowsCapability -Online -Name Rsat.ActiveDirectory* | Add-WindowsCapability -Online
dsa.msc
```

Kontsolak `3taldea.lan` domeinua kudeatzen du bezerotik: UOak, erabiltzaileak eta taldeak ikusten dira.

![](irudiak/sea-18-rsat-bezeroa.jpg)

### Urruneko mahaigaina enpresa batetik bestera

Konfiantza-harremanari esker (ikus 6. atala), enpresa bateko langileak besteko zerbitzarira konekta daitezke RDP bidez, baimena duten taldeetakoak badira bakarrik:

| Norantza | Nork | Nora | Nola baimenduta |
|---|---|---|---|
| 3taldea → enpresa2 | `3TALDEA\IT` taldea | `ENPRESA2-DC` (192.168.71.252) | `ENPRESA2-DC`-ko "Usuarios de escritorio remoto" taldean |
| enpresa2 → 3taldea | `ENPRESA2\G_Zuzendaritza` taldea | WServer (192.168.71.251) | WServer-eko "Usuarios de escritorio remoto" taldean |

- Bi zerbitzarietan: RDP gaituta, NLA aktibatuta eta suebakiko "Escritorio remoto" arau-taldea gaituta.
- Domeinu-kontrolatzaileetan, *Default Domain Controllers Policy*-n "Permitir inicio de sesión a través de Servicios de Escritorio remoto" eskubidea: `Administradores` + `Usuarios de escritorio remoto`.

**Justifikazioa:** baimena taldeei ematen zaie, ez erabiltzaile bakoitzari; IT-ko teknikariek enpresa berriko zerbitzaria kudea dezakete eta zuzendaritzak 3taldea-ko zerbitzarira sar daiteke, baina gainerako langileek ez.

**Proba: `3taldea\asier` (IT) `ENPRESA2-DC`-n saioa hasita (`whoami /groups` → `3TALDEA\IT`):**

![](irudiak/sea-19-rdp-3taldea-enpresa2.jpg)

**Proba: `enpresa2\luken` (zuzendaritza) WServer-en saioa hasita (`whoami /groups` → `ENPRESA2\G_Zuzendaritza`):**

![](irudiak/sea-20-rdp-enpresa2-3taldea.jpg)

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

### enpresa2.lan-en egitura

| OU | Taldea | Erabiltzaileak |
|---|---|---|
| `Enpresa2/Langileak` | `G_Langileak` | ane, jon |
| `Enpresa2/Zuzendaritza` | `G_Zuzendaritza` | miren |

Karpeta partekatua `\\ENPRESA2-DC\Partekatua` (bi taldeek Modify), `P:` unitatean automatikoki (`mapatu.bat`). `G_Langileak`-ek 3taldea-ko DFSko `Langileak\Enpresa2` karpetan idatz dezake:

```powershell
Grant-SmbShareAccess -Name Langileak -AccountName ENPRESA2\G_Langileak -AccessRight Change -Force
```

**3taldea-ko DFSko `Langileak\Enpresa2` karpeta → Seguridad: `ENPRESA2\G_Langileak` (Modificar):**

![](irudiak/sea-07-dfs-enpresa2.png)

**Proba enpresa2-tik: `ENPRESA2\ane`-k `L:\Enpresa2`-n (3taldea-ko DFS) fitxategi bat sortu du:**

![](irudiak/sea-11-trust-fitxategia.jpg)

**3taldea-ko zerbitzarian: fitxategiaren jabea `ane (ENPRESA2\ane)` da (konfiantza-harremanak funtzionatzen du):**

![](irudiak/sea-12-trust-jabea.jpg)

### Taldekideen erabiltzaileak bi enpresetan (rol desberdinekin)

| Erabiltzailea | 3taldea.lan (TungTunning) | enpresa2.lan (ENPRESA2) |
|---|---|---|
| `asier` | `OU=IT` · IT + **Admins. del dominio** (administratzailea) | `OU=Zuzendaritza` · G_Zuzendaritza + **Admins. del dominio** |
| `luken` | `OU=TAILERRA` · TAILERRA | `OU=Zuzendaritza` · G_Zuzendaritza |
| `enol` | `OU=ARRETA` · ARRETA | `OU=Langileak` · G_Langileak |

**Baimenak rolaren arabera:**
- Bakoitzak bere sailaren karpetan idazten du (`Langileak\IT`, `\TAILERRA`, `\ARRETA`, Modify).
- ENPRESA2-n, `G_Langileak` eta `G_Zuzendaritza` taldeek `\\ENPRESA2-DC\Partekatua`-n idazten dute.
- Administratzaileak (asier) bi domeinuak kudeatzen ditu.
- `L:` unitatea automatikoki konektatzen da (`mapatu.bat` + GPO).

**Bi domeinuetan sortuta, PCtik SSH bidez (enpresa2-koak konfiantzaren bidez, `-Server 192.168.71.252`):**

![](irudiak/sea-15-erabiltzaileak.png)

---

## 7. Bekadunaren ikastaroa: AD komandoz, SSH bidez

**Helburua:** bekadunak AD-ko erabiltzaileak, taldeak eta UOak kudeatzen ikastea, edozein ekipotatik eta zerbitzari-gelara joan gabe, **SSH** bidez (trafikoa zifratuta) eta **PowerShell**-eko `ActiveDirectory` moduluarekin.

**Prestaketa:**
- Zerbitzarian (VM 104) **OpenSSH Server** instalatuta dago: *Configuración → Aplicaciones → Características opcionales*, `sshd` zerbitzua automatikoa eta 22 ataka irekita.
- Bekadunaren ekipotik konektatzeko: `ssh Administrador@3taldea.lan@192.168.71.251`, eta gero `powershell`.

**Oinarrizko komandoak:**

| Zer | Komandoa |
|---|---|
| UO bat sortu | `New-ADOrganizationalUnit -Name Bekadunak -Path 'OU=tuning,DC=3taldea,DC=lan'` |
| Talde bat sortu | `New-ADGroup -Name G_Bekadunak -GroupScope Global -Path 'OU=Bekadunak,OU=tuning,DC=3taldea,DC=lan'` |
| Erabiltzailea sortu (desgaituta) | `New-ADUser -Name 'Bekaduna 1' -SamAccountName bekaduna1 -Path 'OU=Bekadunak,...' -Enabled $false` |
| Pasahitza jarri eta gaitu | `Set-ADAccountPassword bekaduna1 -Reset -NewPassword (Read-Host -AsSecureString)` · `Enable-ADAccount bekaduna1` |
| Taldera gehitu | `Add-ADGroupMember -Identity G_Bekadunak -Members bekaduna1` |
| Aldatu | `Set-ADUser bekaduna1 -Department IT -Title Bekaduna` |
| Kontsultatu (iragazkiekin) | `Get-ADUser -Filter 'Department -eq "IT"' -SearchBase 'OU=tuning,DC=3taldea,DC=lan'` |
| Mugitu | `Move-ADObject -Identity '<DN>' -TargetPath 'OU=IT,OU=tuning,DC=3taldea,DC=lan'` |
| Desgaitu (ezabatu ordez) | `Disable-ADAccount bekaduna1` |

**Kontuz:**
- Pasahitza ez da inoiz komandoan idazten: `Read-Host -AsSecureString` erabiltzen da.
- UOak `ProtectedFromAccidentalDeletion` aukerarekin sortzen dira, ustekabean ez ezabatzeko.

**Ariketak bekadunarentzat:**
1. Sortu `OU=Praktikak` eta bertan `G_Praktikak` taldea.
2. Sortu bi erabiltzaile desgaituta, eta gehitu taldera pipe batekin: `Get-ADUser -Filter * -SearchBase 'OU=Praktikak,...' | % { Add-ADGroupMember G_Praktikak -Members $_ }`.
3. Zerrendatu talde bakoitzeko kideak (ikus 1. ataleko kontsulta).

**Proba benetan, PCtik SSH bidez:** `Bekadunak` UOa, `G_Bekadunak` taldea eta `bekaduna1` erabiltzailea (desgaituta, IT saila) sortu dira, eta kontsultak emaitza erakusten du:

![](irudiak/sea-14-bekaduna-ssh.png)

---

## Laburpena

- [x] DFS sortuta eta egiaztatuta (bi zerbitzari, bikoiztu gabe)
- [x] Cron programazioak
- [x] Windows-eko programazioak (babeskopia + antibirusa)
- [x] DNS erregistroak
- [x] Urruneko sarbidea (RDP, SSH, Webmin, RSAT bezerotik)
- [x] Konfiantza-harremana (3taldea.lan ↔ enpresa2.lan, baso-konfiantza bi norabidekoa)
- [x] DFS-ko `L:` unitatea GPO bidez (`Unitateak-mapatu`)
- [x] Taldekideen erabiltzaileak bi enpresetan, rol desberdinekin
- [x] Bekadunaren ikastaroa: AD-ko erabiltzaileak, taldeak eta UOak SSH bidez

---

*TungTunning · 3. taldea · Sistema Eragileak*
