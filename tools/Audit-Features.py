"""Inventory all reachable Lua client surfaces. Review lost keys alongside workflow tests."""
from collections import defaultdict
import csv
from io import StringIO
from pathlib import Path
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
def git(*args, data=None):
    return subprocess.check_output(['git', *args], cwd=root, input=data)

patterns = {
    'setting': r'\b(?:settings|extra|Defaults)\.([A-Za-z_]\w*)|(?:check|choice|number|SetSetting|P\.Set)\(\s*["\'](\w+)["\']',
    'command': r'\bcmd\s*==\s*["\']([a-zA-Z0-9]+)["\']',
    'alias': r'\bSLASH_\w+\s*=\s*["\'](/[a-zA-Z0-9]+)["\']',
    'page': r'\bOpenPage\(\s*["\']([\w ]+)["\']',
    'action': r'\b(?:Action|Button|NavigationButton|IconButton)\(\s*(?:[\w.]+\s*,\s*)?["\']([^\r\n"\\]{2,70})"',
    'tooltip': r'\b(?:Tooltip|AddLine|AddDoubleLine)\(\s*(?:[\w.]+\s*,\s*)?"([^\r\n"\\]{2,70})"',
    'binding': r'\b(?:SetScript|HookScript|RegisterForClicks)\("((?:On(?:Mouse\w+|Click|DoubleClick|ReceiveDrag|Drag\w+|Enter|Leave|KeyDown))|(?:Right|Left)Button\w+)"',
    'handler': r'\bfunction\s+(?:ns\.)?\w+[.:](\w+)\s*\(',
}
searches = {k: re.compile(v) for k,v in patterns.items()}
def surface(p):
    return re.match(r'^ToonKit/(?:(?:UI|Systems|Core)/)?[^/]+\.lua$', p)

def extract(data):
    src = data.decode('utf-8-sig', 'replace')
    src = re.sub(r'(?m)^\s*--[^\n]*','',src)
    keys = set()
    for kind,pattern in searches.items():
        for m in pattern.finditer(src):
            key = next(x for x in m.groups() if x is not None).strip()
            if key and not key.startswith('|'): keys.add((kind,key))
    return keys

def main():
    revisions = git('rev-list','--all','--reverse','--topo-order').decode().splitlines()
    sources = {}
    for rev in revisions:
        for line in git('ls-tree','-r',rev,'--','ToonKit').decode().splitlines():
            info,path = line.split('\t',1)
            if surface(path):
                sources.setdefault((info.split()[2],path),[]).append(rev[:10])
    objects = sorted({oid for oid,_ in sources})
    raw = git('cat-file','--batch',data=('\n'.join(objects)+'\n').encode())
    keys = {}
    offset=0
    for oid in objects:
        end = raw.index(b'\n',offset)
        header = raw[offset:end].decode().split()
        assert header[:2]==[oid,'blob']
        start = end+1
        offset = start+int(header[2])+1
        keys[oid] = extract(raw[start:offset-1])
    seen,where,now = defaultdict(set),defaultdict(set),defaultdict(set)
    for (oid,path),history in sources.items():
        for key in keys[oid]:
            seen[key].update(history)
            where[key].add(path[8:])
    for p in (root/'ToonKit').rglob('*.lua'):
        if surface(p.relative_to(root).as_posix()):
            for key in extract(p.read_bytes()):
                now[key].add(p.relative_to(root/'ToonKit').as_posix())
    order = {key[:10]:i for i,key in enumerate(revisions)}
    result = StringIO()
    out = csv.writer(result,lineterminator='\n')
    out.writerow(['surface','literal_or_symbol','status','first_seen','last_seen','revisions','historical_files','current_files'])
    gone = defaultdict(list)
    for key in sorted(set(seen)|set(now)):
        history=sorted(seen[key],key=order.get)
        status='retained' if history and now[key] else 'new' if now[key] else 'superseded or missing'
        if not now[key]: gone[key[0]].append(key[1])
        out.writerow([*key,status,history[0] if history else '',history[-1] if history else '',len(history),
                      ' '.join(sorted(where[key])),' '.join(sorted(now[key]))])
    report=root/'audit'/'feature-history.csv'
    if '--check' in sys.argv:
        if report.read_text(encoding='utf-8')!=result.getvalue(): raise SystemExit('Regenerate and review feature history')
    else:
        report.write_bytes(result.getvalue().encode())
    print(len(revisions),'revisions',len(objects),'runtime blobs',len(set(seen)|set(now)),'keys')
    for kind,items in gone.items():
        print(kind,len(items),items if kind in ('command','alias','page','setting','binding') else '')
if __name__=='__main__':
    main()
