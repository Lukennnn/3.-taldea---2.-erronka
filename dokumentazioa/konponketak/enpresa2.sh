#!/bin/bash
# Bigarren enpresaren domeinu-kontrolatzailea (VM 113) 3taldea nodoan sortu
# proxmox nodoan root gisa exekutatu: bash enpresa2.sh
set -e
ISO=$(ls /var/lib/vz/template/iso | grep -i -E 'ws.?19|2019|server' | head -1)
[ -n "$ISO" ] || { echo "ERROREA: Windows Server ISOa ez da aurkitu"; ls /var/lib/vz/template/iso; exit 1; }
echo "ISO: $ISO"
ssh -o BatchMode=yes root@192.168.71.216 "test -f /var/lib/vz/template/iso/$ISO" \
  || scp -q "/var/lib/vz/template/iso/$ISO" "root@192.168.71.216:/var/lib/vz/template/iso/$ISO"
echo "ISOa 3taldea nodoan: OK"
pvesh create /nodes/3taldea/qemu --vmid 113 --name enpresa2-dc --ostype win10 \
  --memory 4096 --cores 2 --sockets 1 --machine q35 --scsihw lsi \
  --sata0 ceph-pool:40 --ide2 "local:iso/$ISO,media=cdrom" --boot "order=sata0;ide2" \
  --net0 e1000,bridge=vmbr0 --onboot 1 \
  --description "Bigarren enpresa: enpresa2.lan domeinu-kontrolatzailea (AD DS + DNS). IP 192.168.71.252. Konfiantza-harremana 3taldea.lan-ekin."
pvesh create /nodes/3taldea/qemu/113/status/start
sleep 5
pvesh get /nodes/3taldea/qemu/113/status/current --output-format json | grep -o '"status":"[a-z]*"'
echo "VM 113 sortuta eta piztuta (3taldea nodoa). Kontsolatik Windows instalazioa jarraitu."
