#!/usr/bin/env python3
# VM baten kontsolan testua idatzi (qm monitor -> sendkey). Erabilera: python3 idatzi.py <vmid> <us|es> <fitxategia>
import subprocess, sys, time
vm, km, f = sys.argv[1], sys.argv[2], sys.argv[3]
US = {' ':'spc','-':'minus','/':'slash','.':'dot',',':'comma',';':'semicolon',':':'shift-semicolon',
      '"':'shift-apostrophe',"'":'apostrophe','|':'shift-backslash','\\':'backslash','=':'equal','_':'shift-minus',
      '>':'shift-dot','<':'shift-comma','&':'shift-7','$':'shift-4','*':'shift-8','(':'shift-9',')':'shift-0',
      '#':'shift-3','@':'shift-2','!':'shift-1','%':'shift-5','+':'shift-equal','{':'shift-bracket_left',
      '}':'shift-bracket_right','[':'bracket_left',']':'bracket_right','?':'shift-slash','~':'shift-grave_accent'}
ES = {' ':'spc','-':'slash','.':'dot',',':'comma','/':'shift-7','\\':'alt_r-grave_accent','|':'alt_r-1',
      '"':'shift-2',"'":'minus',':':'shift-dot',';':'shift-comma','(':'shift-8',')':'shift-9','=':'shift-0',
      '$':'shift-4','*':'shift-bracket_right','+':'bracket_right','{':'alt_r-apostrophe','}':'alt_r-backslash',
      '@':'alt_r-2','_':'shift-slash','<':'less','>':'shift-less','#':'alt_r-3','%':'shift-5','&':'shift-6',
      '?':'shift-minus','!':'shift-1','[':'alt_r-bracket_left',']':'alt_r-bracket_right'}
M = US if km == 'us' else ES
def key(c):
    if c in M: return M[c]
    if c.isupper(): return 'shift-' + c.lower()
    return c
p = subprocess.Popen(['qm', 'monitor', vm], stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, text=True)
for line in open(f, encoding='utf-8'):
    line = line.rstrip('\n')
    if not line or line.startswith('#!'): continue
    for c in line:
        p.stdin.write('sendkey %s\n' % key(c)); p.stdin.flush(); time.sleep(0.05)
    p.stdin.write('sendkey ret\n'); p.stdin.flush()
    print('>', line); time.sleep(4)
p.stdin.write('quit\n'); p.stdin.flush(); p.wait(timeout=10)
