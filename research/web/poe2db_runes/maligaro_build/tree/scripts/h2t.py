import re, sys, html
src, url, out = sys.argv[1], sys.argv[2], sys.argv[3]
h = open(src, encoding='utf-8').read()
# main content only
s = h.find('role="main"'); s = h.find(">", s) + 1 if s >= 0 else -1
if s < 0: s = 0
e = h.find('<footer', s)
if e < 0: e = len(h)
h = h[s:e]
h = re.sub(r'(?is)<(script|style|form|noscript)[^>]*>.*?</\1>', '', h)
h = re.sub(r'(?is)<ul class="nav nav-tabs.*?</ul>', '', h)
h = re.sub(r'(?is)<div class="passive-icon-container passive-icon-type__(\w+)[^"]*">.*?</div>\s*</div>', lambda m: '\n@@TYPE:%s@@' % m.group(1), h)
h = re.sub(r'(?i)<div class="col">', '\n@@ENTRY@@\n', h)
h = re.sub(r'(?is)<h([1-6])[^>]*>(.*?)</h\1>', lambda m: '\n\n' + '#'*min(int(m.group(1)),3) + ' ' + re.sub('<[^>]+>','',m.group(2)).strip() + '\n', h)
h = re.sub(r'(?i)<br\s*/?>', '\n', h)
h = re.sub(r'(?i)</(div|p|li|tr|h\d|table|ul)>|<(div|p|li|tr|table|ul)[^>]*>', '\n', h)
h = re.sub(r'(?i)</t[dh]>', ' | ', h)
h = re.sub(r'<[^>]+>', '', h)
h = html.unescape(h)
lines = [re.sub(r'[ \t ]+', ' ', l).strip() for l in h.split('\n')]
res = []; pending_entry = False; typ = ''
for l in lines:
    if not l: continue
    if l == '@@ENTRY@@':
        pending_entry = True; typ = ''; res.append(''); continue
    m = re.match(r'@@TYPE:(\w+)@@(.*)', l)
    if m:
        typ = m.group(1); l = m.group(2).strip()
        if not l: continue
    if pending_entry and not l.startswith('#'):
        res.append('## ' + l + (' [%s]' % typ if typ else '')); pending_entry = False; continue
    if l.startswith('#'): res.append('')
    res.append(l)
txt = '\n'.join(res)
txt = re.sub(r'\n{3,}', '\n\n', txt).strip()
open(out, 'w', encoding='utf-8').write('# Source: %s (fetched 2026-12-14) - PoE2\n\n' % url + txt + '\n')
