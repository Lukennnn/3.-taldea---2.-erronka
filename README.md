# 3. taldea · 2. erronka · Tung-Tuning

Intraneta (WAE): klaseko "Nola sortu web aplikazio bat" dokumentuaren egitura.

```
intranet/
├── index.html          saioa hasi + iruzkinak + GLPI esteka
├── css/estiloa.css
├── js/index.js         login, getAll, insert (fetch, kanpo liburutegirik gabe)
└── php/
    ├── login/index.php
    ├── getAll/index.php
    └── insert/index.php
sql/intranet_db.sql     taulak eta prozedurak (DBKS)
```

- Zerbitzaria: Ubuntu Server (Proxmox, VM 111), Apache + PHP + MySQL, HTTPS.
- Helbidea: https://192.168.71.240/intranet/
- PHP fitxategietako `$pass` zerbitzarian bakarrik dago (ez da GitHub-era igotzen).
