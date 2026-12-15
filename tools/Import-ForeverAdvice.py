"""Generate exact-build Forever effect facts; does not run tests or touch releases."""
from pathlib import Path
import hashlib
import importlib.util
import json
ROOT=Path(__file__).resolve().parent.parent
spec=importlib.util.spec_from_file_location('effect_import',ROOT/'tools/Import-EffectCoverage.py')
module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
# Reproduce the older snapshots from their pinned facts, with no
# transfer of observed server rates to another build.
manifest=ROOT/'ToonKit/SOURCE-MANIFEST.json'
data=json.loads(manifest.read_text(encoding='utf-8'))
snapshots={}
for version in ('70959','71139','71427'):
    build='1.60.1.'+version
    if version=='71427':
        path,facts=module.snapshot(build,equipment=True)
        if any(not facts['tables'][name] for name in module.TABLES):
            raise ValueError("Empty Forever effect input")
    else:
        path=ROOT/'.sources/content'/('effect-facts-'+build+'.json')
        facts=json.loads(path.read_text(encoding='utf-8'))
    digest=hashlib.sha256(path.read_bytes()).hexdigest()
    if facts['build']!=build:raise ValueError("Effect identity mismatch")
    existing=next((r for r in data['sources'] if r.get('localFile')==path.name),None)
    if existing and existing['sha256']!=digest:raise ValueError("Changed effect snapshot "+build)
    if not existing:
        data['sources'].append(dict(url='https://wago.tools/db2',localFile=path.name,
            revision=build,component="Forever effects",sha256=digest,purpose='Numeric item and set effects. Input table hashes in snapshot.'))
    overrides={}
    if version=='70959':
        rates=ROOT/'.sources/content/forever-proc-rates-20261118.json'
        pin=next(r for r in data['sources'] if r.get('localFile')==rates.name)
        if hashlib.sha256(rates.read_bytes()).hexdigest()!=pin['sha256']:raise ValueError('Changed proc evidence')
        report=json.loads(rates.read_text(encoding='utf-8'))
        effects={int(r['ID']):r for r in facts['tables']['ItemEffect']}
        for link in facts['tables']['ItemXItemEffect']:
            observation=report['rates'].get(str(link['ItemID']))
            effect=effects.get(int(link['ItemEffectID']))
            if observation and effect and int(effect['SpellID'])==observation['spell']:
                overrides[str(effect['ID'])]={**observation,'source':report['source']}
        facts['foreverObservedRates']=overrides
    result=module.compile(facts)
    result['observedRatesJoined']=len(overrides)
    snapshots[version]=result
    print(build,len(result['items']),'effect entries,',len(result['sets']),'sets')
output=ROOT/'ToonKit/Data/ForeverAdviceFacts.lua'
output.write_text('local addonName, ns = ...\n-- Exact Forever client builds. Runtime chooses by build number.\nns.Data.foreverAdviceFacts='+module.lua(snapshots)+'\n',encoding='utf-8')
manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
