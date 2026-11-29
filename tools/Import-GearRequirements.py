"""Reproduce historical 70170 and 70450 snapshots outside the live TOC."""
from pathlib import Path
import csv,hashlib,json,runpy,urllib.request
ROOT=Path(__file__).resolve().parent.parent
lua=runpy.run_path(str(ROOT/'tools/Import-EffectCoverage.py'))['lua']
def rows(build,name):
    p=ROOT/'.sources/research'/('client-'+build)/(name+'.csv')
    url='https://wago.tools/db2/'+name+'/csv?build=1.60.1.'+build
    if not p.exists():
        p.parent.mkdir(parents=True,exist_ok=True)
        p.write_bytes(urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'ToonKit-source-research'}),timeout=120).read())
    with p.open(encoding='utf-8-sig',newline='') as f:data=list(csv.DictReader(f))
    return data,{'url':url,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
def main():
    output={};manifest=ROOT/'ToonKit/SOURCE-MANIFEST.json';m=json.loads(manifest.read_text(encoding='utf-8'))
    for build in ('70170','70450'):
        path=ROOT/'.sources/content'/('crafting-facts-'+build+'.json')
        if path.exists():data=json.loads(path.read_text(encoding='utf-8'))
        else:
            tables={};sources=[]
            for name in ('SpellEffect','SpellReagents','SkillLineAbility','ItemSparse','ItemEffect','ItemXItemEffect','SkillLine'):
                tables[name],source=rows(build,name);sources.append(source)
            def n(r,k):return int(float(r.get(k) or 0))
            skills={n(r,'ID'):r['DisplayName_lang'] for r in tables['SkillLine']}
            reagents={n(r,'SpellID'):[{'id':n(r,'Reagent_'+str(i)),'count':n(r,'ReagentCount_'+str(i))} for i in range(8) if n(r,'Reagent_'+str(i))>0 and n(r,'ReagentCount_'+str(i))>0] for r in tables['SpellReagents']}
            ability={n(r,'Spell'):r for r in tables['SkillLineAbility'] if n(r,'SkillLine') in (164,165,171,197,202,333,185,129)}
            learned={n(r,'ID'):n(r,'SpellID') for r in tables['ItemEffect'] if n(r,'TriggerType')==6}
            sparse={n(r,'ID'):r for r in tables['ItemSparse']};plans={}
            for r in tables['ItemXItemEffect']:
                spell=learned.get(n(r,'ItemEffectID'));iid=n(r,'ItemID')
                if spell and iid in sparse:plans.setdefault(spell,[]).append({'id':iid,'skill':n(sparse[iid],'RequiredSkill'),'rank':n(sparse[iid],'RequiredSkillRank')})
            items={}
            for r in tables['SpellEffect']:
                sid=n(r,'SpellID');iid=n(r,'EffectItemType')
                if n(r,'Effect')!=24 or n(r,'DifficultyID')!=0 or sid not in ability or iid<=0:continue
                skill=n(ability[sid],'SkillLine')
                items.setdefault(iid,[]).append({'spell':sid,'skill':skill,'profession':skills.get(skill,'Profession #'+str(skill)),
                    'rank':n(ability[sid],'MinSkillLineRank'),'materials':reagents.get(sid,[]),'plans':plans.get(sid,[]),
                    'output':float(r['EffectBasePointsF']),'source':'Client 1.60.1.'+build+' create-item / SpellReagents / SkillLineAbility facts'})
            data={'build':build,'sources':sources,'items':items};path.write_text(json.dumps(data,separators=(',',':')),encoding='utf-8')
        output[build]={'build':build,'items':{int(k):v for k,v in data['items'].items()}}
        m['sources']=[v for v in m['sources'] if v.get('localFile')!=path.name]+[{'url':'https://wago.tools/db2','localFile':path.name,'generated':'2026-10-21','sha256':hashlib.sha256(path.read_bytes()).hexdigest()}]
        print(build,len(data['items']),'created items with recipe/material facts')
    (ROOT/'ToonKit/Data/CraftingCoverage.lua').write_text('local addonName, ns = ...\n-- Numeric client facts, not proof of recipe acquisition or availability.\nns.Data.craftingCoverage='+lua(output)+'\n',encoding='utf-8')
    manifest.write_text(json.dumps(m,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':main()
