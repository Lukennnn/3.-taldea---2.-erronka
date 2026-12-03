#!/bin/bash
# Konponketak Proxmox nodotik (root). Erabilera: bash konpondu.sh <fasea>
case "$1" in
agent)   # zein VMk duten QEMU guest agent-a
  for i in 104 106 111 112; do printf "VM %s agent: " $i; qm agent $i ping >/dev/null 2>&1 && echo BAI || echo EZ; done ;;
jquery)  # WAE KP2: jQuery lokalean (kanpo dependentziarik gabe) - VM 111
  qm guest exec 111 --timeout 90 -- bash -c 'cd /var/www/html/intranet && mkdir -p js && wget -qO js/jquery.min.js https://code.jquery.com/jquery-3.7.1.min.js && sed -i "s#https://code.jquery.com/jquery-3.7.1.min.js#js/jquery.min.js#" index.html && grep -n "script" index.html && ls -l js' ;;
wpcheck) # VM 112 WordPress egoera
  qm guest exec 112 --timeout 60 -- bash -c 'ls /var/www/html | head; mysql -e "show databases"' ;;
*) echo "fasea: agent | jquery | wpcheck" ;;
esac
