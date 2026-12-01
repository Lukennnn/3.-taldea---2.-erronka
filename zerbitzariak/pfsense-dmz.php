<?php
// pfSense: DMZ interfazea (em2 -> OPT1 "DMZ" 192.168.20.254/24), arauak eta NAT WAN:8443 -> 192.168.20.21:443
// php pf-dmz.php check  -> ez du ezer aldatzen
// php pf-dmz.php apply  -> aldaketak egin
require_once("config.inc");
require_once("interfaces.inc");
require_once("filter.inc");
require_once("util.inc");

$mode = $argv[1] ?? 'check';
$config = parse_config(true);

$ifs = get_interface_list();
echo "Txartelak: " . implode(", ", array_keys($ifs)) . "\n";
foreach ($config['interfaces'] as $k => $v) echo " - $k = " . ($v['if'] ?? '') . " " . ($v['ipaddr'] ?? '') . " " . ($v['descr'] ?? '') . "\n";
if (!does_interface_exist('em2')) { echo "em2 EZ DAGO (pfSense berrabiarazi behar da?)\n"; exit(1); }
if (isset($config['interfaces']['opt1'])) { echo "opt1 badago lehendik, ez da ezer aldatu.\n"; exit(1); }
if ($mode != 'apply') { echo "CHECK amaituta (ez da ezer aldatu).\n"; exit(0); }

// 1. Interfazea
$config['interfaces']['opt1'] = [
    'descr' => 'DMZ',
    'if' => 'em2',
    'enable' => '',
    'ipaddr' => '192.168.20.254',
    'subnet' => '24',
    'spoofmac' => '',
];

// 2. DMZ arauak (goitik behera): DNS pfSense-ri -> LAN-era EZ -> beste guztia (Internet) bai
$r = &$config['filter']['rule'];
$r[] = ['type' => 'pass', 'interface' => 'opt1', 'ipprotocol' => 'inet', 'protocol' => 'tcp/udp',
        'source' => ['network' => 'opt1'], 'destination' => ['network' => 'opt1ip', 'port' => '53'],
        'descr' => 'DMZ: DNS pfSense-ri'];
$r[] = ['type' => 'block', 'interface' => 'opt1', 'ipprotocol' => 'inet',
        'source' => ['network' => 'opt1'], 'destination' => ['network' => 'lan'],
        'descr' => 'DMZ: LAN-era sarbiderik EZ'];
$r[] = ['type' => 'block', 'interface' => 'opt1', 'ipprotocol' => 'inet',
        'source' => ['network' => 'opt1'], 'destination' => ['network' => '(self)'],
        'descr' => 'DMZ: pfSense-ra sarbiderik EZ'];
$r[] = ['type' => 'pass', 'interface' => 'opt1', 'ipprotocol' => 'inet',
        'source' => ['network' => 'opt1'], 'destination' => ['any' => ''],
        'descr' => 'DMZ: Internetera irten'];
unset($r);

// 3. NAT: kanpotik WordPress-era (8443 -> 443)
$config['nat']['rule'][] = [
    'source' => ['any' => ''],
    'destination' => ['network' => 'wanip', 'port' => '8443'],
    'ipprotocol' => 'inet',
    'protocol' => 'tcp',
    'target' => '192.168.20.21',
    'local-port' => '443',
    'interface' => 'wan',
    'descr' => 'WordPress DMZ HTTPS',
    'associated-rule-id' => 'pass',
];

write_config("DMZ (em2, 192.168.20.254/24) + arauak + NAT WAN:8443 -> 192.168.20.21:443");
interface_configure('opt1', true);
filter_configure_sync();
echo "APPLY OK\n";
