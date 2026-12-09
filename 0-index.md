---
permalink: /
title: Hasiera
---

<section class="hero">
  <p class="hero-kicker">2. Erronka · 3. taldea</p>
  <h1>Tung<span>Tunning</span></h1>
  <p>Gure enpresak beste enpresa bat erosi du. Azpiegitura osoa Proxmox klusterrean dago, pfSense suebakiaren atzean: intraneta, GLPI, SFTP, WordPress DMZ-n, Windows domeinua, VPNa eta babeskopiak.</p>
  <div class="chips">
    <span class="chip hot">3taldea.lan</span>
    <span class="chip">Proxmox klusterra</span>
    <span class="chip">Ceph</span>
    <span class="chip">pfSense</span>
    <span class="chip">VPN IPsec</span>
    <span class="chip">Intraneta</span>
    <span class="chip">GLPI</span>
    <span class="chip">WordPress DMZ</span>
  </div>
</section>

<section class="home-section">
  <div class="facts">
    <div class="fact"><small>Kanpoko sarea</small><strong>192.168.71.0/24</strong></div>
    <div class="fact"><small>LAN</small><strong>192.168.1.0/24</strong></div>
    <div class="fact"><small>DMZ</small><strong>192.168.20.0/24</strong></div>
    <div class="fact"><small>pfSense</small><strong>192.168.71.240</strong></div>
  </div>
</section>

<section class="home-section">
  <h2>Dokumentazioa</h2>
  <div class="cards">
    <a class="card" href="{{ '/1-wae.html' | relative_url }}"><span class="card-code">WAE</span><span class="card-title">Web Aplikazioak</span><span class="card-desc">Intraneta, login-a, iruzkinak, babeskopiak eta GitHub.</span></a>
    <a class="card" href="{{ '/2-sistema-eragileak.html' | relative_url }}"><span class="card-code">SEA</span><span class="card-title">Sistema Eragileak</span><span class="card-desc">DFS, cron, Windows atazak, DNS, RDP eta konfiantza-harremana.</span></a>
    <a class="card" href="{{ '/3-sare-zerbitzuak.html' | relative_url }}"><span class="card-code">SZERI</span><span class="card-title">Sare Zerbitzuak</span><span class="card-desc">Sareak, web zerbitzariak, HTTPS, SFTP eta DNS.</span></a>
    <a class="card" href="{{ '/4-sistema-banatuak.html' | relative_url }}"><span class="card-code">SB</span><span class="card-title">Sistema Banatuak</span><span class="card-desc">Proxmox klusterra, Ceph, babeskopiak eta HA.</span></a>
    <a class="card" href="{{ '/5-datu-baseak.html' | relative_url }}"><span class="card-code">DBKS</span><span class="card-title">Datu-baseak</span><span class="card-desc">MySQL, erabiltzaileak, prozedurak eta MongoDB.</span></a>
    <a class="card" href="{{ '/6-segurtasuna.html' | relative_url }}"><span class="card-code">SIA</span><span class="card-title">Segurtasuna</span><span class="card-desc">pfSense, DMZ, telelanerako VPNa eta IDS.</span></a>
    <a class="card" href="{{ '/7-hardware.html' | relative_url }}"><span class="card-code">HW</span><span class="card-title">Hardwarea</span><span class="card-desc">CPD-a, SAI-a, berreskuratze-irudiak eta lizentziak.</span></a>
    <a class="card" href="{{ '/8-jasangarritasuna.html' | relative_url }}"><span class="card-code">IRAUNK</span><span class="card-title">Jasangarritasuna</span><span class="card-desc">Plana, ekonomia zirkularra eta sentsoreak.</span></a>
  </div>
</section>

<section class="home-section">
  <h2>Sarearen eskema</h2>
  <div class="diagram"><img src="{{ '/irudiak/sare-eskema.png' | relative_url }}" alt="Tung-Tuning sarearen eskema"></div>
</section>

<section class="home-section">
  <h2>Azpiegitura laburki</h2>
  <table>
    <thead><tr><th>Makina</th><th>Sistema</th><th>Funtzioa</th><th>IP helbidea</th></tr></thead>
    <tbody>
      <tr><td>proxmox / 3taldea</td><td>Proxmox VE</td><td>Klusterra eta Ceph</td><td><code>.215 / .216</code></td></tr>
      <tr><td>VM 105</td><td>pfSense</td><td>Suebakia, NAT, VPNa, IDS</td><td><code>192.168.71.240</code></td></tr>
      <tr><td>VM 104</td><td>Windows Server 2019</td><td>AD 3taldea.lan, DNS, DHCP, DFS</td><td><code>192.168.71.251</code></td></tr>
      <tr><td>VM 113</td><td>Windows Server</td><td>AD enpresa2.lan (konfiantza)</td><td><code>192.168.71.252</code></td></tr>
      <tr><td>NAS</td><td>OpenMediaVault 8</td><td>RAID 5, babeskopiak (SMB)</td><td><code>192.168.71.209</code></td></tr>
      <tr><td>CT 114 / CT 115</td><td>Debian</td><td>QDevice / HA weba</td><td><code>.253 / Ceph</code></td></tr>
      <tr><td>VM 111</td><td>Ubuntu 26.04</td><td>Intraneta, GLPI, SFTP</td><td><code>192.168.1.22</code></td></tr>
      <tr><td>VM 112</td><td>Ubuntu</td><td>WordPress (DMZ)</td><td><code>192.168.20.21</code></td></tr>
      <tr><td>VM 106</td><td>Windows 11</td><td>MongoDB</td><td><code>192.168.71.245</code></td></tr>
    </tbody>
  </table>
</section>

<section class="home-section">
  <h2>Taldea</h2>
  <div class="team">
    <div class="member"><span class="avatar">A</span><span><b>Asier Larrañaga</b><small>3. taldea</small></span></div>
    <div class="member"><span class="avatar">E</span><span><b>Enol Naveran</b><small>3. taldea</small></span></div>
    <div class="member"><span class="avatar">L</span><span><b>Luken Pagaldai</b><small>3. taldea</small></span></div>
  </div>
</section>
