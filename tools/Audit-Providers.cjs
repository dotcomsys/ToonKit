// Offline only. Evidence families are deliberately coarser than individual
// rows. A matching pin is not proof of a live drop, path, price or cooldown.
const fs=require('fs'),path=require('path'),crypto=require('crypto'),assert=require('assert/strict')
process.chdir(path.join(__dirname,'..'))
const read=file=>fs.readFileSync(file,'utf8').replace(/^\uFEFF/,'')
const manifest=JSON.parse(read('ToonKit/SOURCE-MANIFEST.json'))
const sources=require('./SourceEvidence.cjs')(manifest.sources)
const revision=manifest.catalogRevision
const index=read('ToonKit/Data/SourceIndex.lua')
const toc=read('ToonKit/ToonKit.toc')
assert.equal(manifest.ruleset,'forever')
assert.equal(manifest.interface,16001)
assert.equal(manifest.profile,'redistributable')
assert.equal(toc.match(/^## Version: (\S+)/m)[1],revision)
assert(index.includes('revision="'+revision+'"'))
const unique=a=>[...new Set(a)].sort()
const sha=bytes=>crypto.createHash('sha256').update(bytes).digest('hex')
const all=new Map(),files=new Map(),groups=new Map(),bytes=new Map()
let duplicate=0,conflict=0
for(const [i,r] of sources.entries()){
  assert(r.component && r.revision && r.url && (r.license||r.projectLicense),r.localFile)
  assert(!['blocked','restricted'].includes(r.distribution) && r.license!=='NOASSERTION',r.localFile)
  const hash=r.sha256,name=r.localFile
  assert(/^[0-9a-f]{64}$/i.test(hash) && !path.isAbsolute(name) && !name.split('/').includes('..'),name)
  const file=[name,'.by-sha256/'+hash+'/'+name].map(p=>'.sources/content/'+p).find(p=>{
    if(!fs.existsSync(p)||!fs.statSync(p).isFile())return false
    if(!bytes.has(p))bytes.set(p,sha(fs.readFileSync(p)))
    return bytes.get(p)===hash
  })
  assert(file,'Missing or changed source: '+name)
  const k=name.toLowerCase()
  if(files.has(k)){duplicate++;if(files.get(k)!==hash)conflict++}
  files.set(k,hash)
  if(!all.has(k))all.set(k,new Set())
  all.get(k).add(hash)
  if(!groups.has(r.component))groups.set(r.component,[])
  groups.get(r.component).push({...r,n:i+1,file})
}
assert(index.includes('duplicates='+duplicate+',conflicts='+conflict+','))
const modules=toc.split(/\r?\n/).map(s=>s.trim().replaceAll('\\','/')).filter(s=>/\.lua$/.test(s))
const code=modules.map(p=>[p.slice(0,-4),read('ToonKit/'+p).replace(/--[^\n]*/g,'')])
const consumers=code.filter(([p])=>!p.startsWith('Data/'))
const data=code.filter(([p])=>p.startsWith('Data/')).map(([p,s])=>[p.slice(5),s])
const patterns={
  'Dungeon and raid journal':[/Aegis|Spyglass|Dungeons|DungeonRoutes|Dungeon Routes|forever-raids/,/^(Dungeon|NativeJournal|Encounter|ClassAdvice|ForeverRaids|LiveForever|ForeverPolicy)/,'gear hall class-prep raids blueprint','Require encounter identity. Guide gaps and unknown loot stay unresolved.'],
  'Books':[/Librarian|library-guide/,/^(Book|Library)/,'providers','Match donation quest. Suppress disputed coordinates.'],
  'Travel':[/travel|flight-revisions/,/^(Travel|Transport|Flight|Town|Map)/,'flights routes','Separate endpoint reports from build and stop matched timers.'],
  'Equipment and quests':[/AllTheThings|EverythingQuests/,/^(Gear|Quest|Blackwood|Editorial)/,'gear equipment','Source listings are distinct from eligible, obtainable upgrades.'],
  'Journey':[/polestar$|polestar-campaign|solo-leveling/,/^(Polestar|Solo|Original)/,'journey journey-workflow','Reconcile with current quest, faction and route evidence.'],
  'Professions':[/profession|JIVESCORP|foreverdb|craft-notes/,/^(Distribution|Profession|Trainer)/,'materials material-browser production','Prefer native recipe facts. Earlier catalog associations do not prove current quantities or skills.'],
  'Talents':[/talent|WoWForeverBuilds/,/^(BuildGuides|Talent|Wowhead)/,'talents wowhead','Native trees govern compatibility. Distinguish provider and inferred order.'],
  'Walking':[/walking-terrain/,/^Walking/,'routes','Load regional terrain on demand. No direct bearing treated as a solved path.'],
  'Historical or comparison input':[/historical-baseline|wowsims/,/^SourceIndex/,'providers','Source archive and diagnostics. A pin alone cannot authorize current stat effects.']
}
const output=[['layer','provider','revision','edition','build','retrieval or check','license or evidence scope','input count','first manifest row (1-based)','paths with conflicting hashes','family','table modules or API','static readers','regressions','decision boundary']]
const registry=[['manifest row','component','original source','relative path','sha256','edition','client build','revision','retrieval or check','license','category','verification','conflicting pin rows','related runtime modules','related readers','evidence boundary']]
const pinsByPath=new Map()
for(const rows of groups.values())for(const r of rows){
  const key=r.localFile.toLowerCase()
  if(!pinsByPath.has(key))pinsByPath.set(key,[])
  pinsByPath.get(key).push(r)
}
const readers=rx=>consumers.filter(([,s])=>rx.test(s)).map(([p])=>p)
const linkage=new Map()
for(const [file,s] of data){
  const fields=unique([...s.matchAll(/\b(?:ns\.Data|ns|D|data|Data)\.(\w+)\s*=(?!=)/g)].map(m=>m[1]))
  if(file==='OriginalCircuits')fields.push('originalRoutes')
  if(file==='FlightRevisions')fields.push('flightRoutes','routeBuilds')
  const matches=fields.length?readers(new RegExp('\\b(?:ns\\.Data|ns|D|data|Data)\\.(?:'+fields.join('|')+')\\b')):[]
  linkage.set(file,{fields,matches})
}
for(const [name,rows] of groups){
  const pins=unique(rows.map(r=>String(r.revision)))
  assert(index.includes('{name='+JSON.stringify(name)+',count='+rows.length+',missing=0,revisions={'+pins.map(p=>JSON.stringify(p)).join(',')+'}}'),name)
  const clusters=new Map()
  for(const row of rows){
    const root=row.localFile.split('/').slice(0,/^(fresh|historic)\//.test(row.localFile)?2:1).join('/')
    const key=[root,row.revision,row.license||row.projectLicense,row.build].join('|')
    if(!clusters.has(key))clusters.set(key,{root,items:[]})
    clusters.get(key).items.push(row)
  }
  for(const {root,items} of clusters.values()){
    const first=items[0]
    const domain=Object.keys(patterns).find(key=>patterns[key][0].test(name==='forever-refresh'?root:name))
    assert(domain,name+' '+root)
    const [,rx,tests,boundary]=patterns[domain]
    const tables=[...linkage.keys()].filter(file=>rx.test(file))
    if(domain==='Walking')tables.push('ToonKit_Walking*')
    const users=domain==='Walking'?['Systems/WalkingNavigation']:unique(tables.flatMap(k=>linkage.get(k).matches))
    assert(users.length,domain)
    const conflicts=unique(items.filter(r=>all.get(r.localFile.toLowerCase()).size>1).map(r=>r.localFile)).length
    const date=name==='toonkit-talent-notes'?JSON.parse(read(first.file)).checked+' checked':first.retrieved||'unrecorded'
    const build=first.build||first.localFile.match(/1\.60\.1\.\d+/)?.[0]||'unspecified'
    for(const r of items){
      const conflicts=pinsByPath.get(r.localFile.toLowerCase()).filter(p=>p.sha256!==r.sha256).map(p=>p.n)
      const book=/library books\.lua$/i.test(r.localFile)
      const linked=book?[...linkage.keys()].filter(f=>patterns.Books[1].test(f)):tables
      const readers=book?unique(linked.flatMap(k=>linkage.get(k).matches)):users
      registry.push([r.n,name,r.url,r.localFile,r.sha256,'Forever projection',r.build||r.localFile.match(/1\.60\.1\.\d+/)?.[0]||'unspecified',
        r.revision,r.retrieved||(name==='toonkit-talent-notes'?date:'unrecorded'),r.license||r.projectLicense,
        book?'Books':domain,'SHA256 + '+(conflicts.length?'structured comparison + provider-claims':book?'providers':tests),
        conflicts.join(' '),linked.join(' '),readers.join(' '),book?patterns.Books[3]:boundary])
    }
    output.push(['manifest',name+' / '+root,first.revision,'Forever scope',build,date,first.license||first.projectLicense,items.length,first.n,conflicts,domain,tables.join(' '),users.join(' '),tests,boundary])
  }
}
for(const [file,{fields,matches}] of linkage){
  const domain=Object.keys(patterns).find(key=>patterns[key][1].test(file))
  const [,,tests,boundary]=patterns[domain]||[null,null,'providers','Visibility alone does not authorize a recommendation.']
  const dates=file==='Editorial'?unique([...read('ToonKit/Data/Editorial.lua').matchAll(/retrieved (\d{4}-\d{2}-\d{2})/g)].map(m=>m[1])).join(' '):''
  const build=file==='LiveForever'?manifest.liveIntegration.sourceBuild:file==='DungeonSurveys'?71427:file==='Distribution'?'71346 (recipe catalog)':'per record or unspecified'
  output.push(['loaded data',file,revision,'Forever',build,dates||'see inputs','ToonKit license and upstream notices','','','',domain||'Core',fields.join(' '),matches.join(' ')||'indirect or no static reader',tests,boundary])
}
const api=unique(consumers.flatMap(([,s])=>[...s.matchAll(/\b(C_[A-Za-z0-9]+)(?:\.|["'])/g)].map(m=>m[1])))
for(const key of api){
  const users=readers(new RegExp('\\b'+key+'\\b'))
  output.push(['client API',key,'runtime','Forever','GetBuildInfo','session','native read or action','','','','Runtime',key,users.join(' '),'','Availability is client dependent. Check in game.'])
}
const dynamic=[
  ['Auctionator',/\bAuctionator\b/,'market','Secondary scan price. Current complete native auction sample takes priority.'],
  ['TradeSkillMaster',/\bTSM_API\b/,'market','Market or minimum buyout fallback. Not a live listing.'],
  ['GearQuestForever',/\bGearQuestForever\b/,'equipment','User opens the installed log. No external item scores imported.'],
  ['Party replies',/\bC_ChatInfo\b/,'party-quests','Use current party replies only. No response does not establish quest absence.'],
  ['Local flights',/\b(?:timedFlights|offeredFlights)\b/,'flights','An offered flight is not a measured ride. Match stops, faction and build.'],
  ['Raid observations',/\b(?:RaidEvidence|ObservedRaidDrops)\b/,'gear raids','Local evidence belongs to its observed encounter only.'],
  ['Character and account state',/\bns\.(?:char|db)\b/,'load','Saved preferences and observations remain local.']
]
for(const [key,rx,tests,boundary] of dynamic){
  const users=readers(rx)
  assert(users.length,key)
  output.push(['optional or local',key,'runtime','Forever session','client dependent','session','no bundled external database','','','','Runtime',key,users.join(' '),tests,boundary])
}
for(const row of output.slice(1))for(const name of row[13].split(' ').filter(Boolean))assert(fs.existsSync('tests/'+name+'.lua'),name)
const csv=rows=>rows.map(line=>line.map(cell=>'"'+String(cell).replaceAll('"','""')+'"').join(',')).join('\n')+'\n'
function save(file,body){
  if(process.argv.includes('--check'))assert(read(file).replace(/\r\n/g,'\n')===body,file+' stale. Review the changes and run node tools/Audit-Providers.cjs')
  else fs.writeFileSync(file,body)
}
require('./ProviderFacts.cjs')([...groups.values()].flat(),save)
save('audit/providers-'+revision.replace(/\./g,'')+'.csv',csv(output))
save('audit/provider-registry.csv',csv([registry[0],...registry.slice(1).sort((a,b)=>a[0]-b[0])]))
// Source discovery, not proof of execution. Keep historical and indirect
// transformations visible even where no current data module refers to them.
const scripts=fs.readdirSync('tools').filter(f=>/\.(py|cjs|ps1)$/i.test(f)).sort()
const pipeline=[['script','referenced scripts','named data modules','explicit revisions','literal API namespaces','review flags']]
for(const file of scripts){
  const source=read('tools/'+file)
  const related=scripts.filter(f=>file!==f&&source.includes(f))
  const tables=data.map(([name])=>name).filter(n=>source.includes(n+'.lua'))
  const hashes=unique([...source.matchAll(/\b[a-f0-9]{40}\b/g)].map(m=>m[0]))
  const namespaces=api.filter(n=>source.includes(n+'.'))
  const flags=unique([...source.matchAll(/\b(classic|tbc|wrath|retail|historical|anniversary|fallback|estimate|unverified|research)\b/ig)].map(m=>m[0].toLowerCase()))
  pipeline.push([file,related.join(' '),tables.join(' '),hashes.join(' '),namespaces.join(' '),flags.join(' ')])
}
save('audit/provider-tools.csv',csv(pipeline))
console.log({inputs:sources.length,providers:groups.size,paths:all.size,distinctHashConflicts:[...all.values()].filter(v=>v.size>1).length,loadedTables:data.length,api:api.length})
