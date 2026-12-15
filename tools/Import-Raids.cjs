const fs=require("fs"),crypto=require("crypto"),path=require("path")
process.chdir(path.join(__dirname,".."))
const manifest='ToonKit/SOURCE-MANIFEST.json', m=JSON.parse(fs.readFileSync(manifest))
const component='forever-raids'
m.sources=m.sources.filter(r=>r.component!==component)
function read(folder,revision,repo,name){
 const localFile=folder+'/'+revision+'/'+path.basename(name)
 const bytes=fs.readFileSync('.sources/content/'+localFile)
 m.sources.push({localFile,revision,component,url:'https://github.com/'+repo+'/blob/'+revision+'/'+name,license:'MIT',sha256:crypto.createHash('sha256').update(bytes).digest('hex')})
 return bytes.toString()
}
const spy=f=>read(component,'0146097586a96f7e830500b981af9ca8fb07f314','Karl-HeinzSchneider/WoW-Spyglass',f)
const guide=f=>read('pytte','26602819f3b72f61dde095e52da0f4ab1e113dfe','axlroden/PytteRaidGuide',f)
const att=f=>read('raid-att','c36cf7b62d21b8caf4748cd616bbb987006a61b9','ATTWoWAddon/AllTheThings',f)
fs.writeFileSync('ToonKit/Licenses/AllTheThingsRaids-MIT.txt',att('LICENSE'))
// Explicit top-level drop items only. Exclude quest rewards, token
// redemptions, nested items and commented historical tables.
function raidReports(file){
 const title={hyjal_summit:'hyjal summit',the_barrow_deeps:'barrow deeps',onyxias_lair:"onyxia's lair"}[file]
 const text=att('.contrib/.db/forever/dungeons & raids/1.0 - '+title+'.lua').replaceAll('\r','').replace(/--\[\[[\s\S]*?\]\]/g,'')
 const rows=[]
 for(const [,kind,id,body] of text.matchAll(/^\t\t([en])\((\d+|ZONE_DROPS), \{([^]*?)^\t\t\}\),/gm)){
   const npc=kind==='n'?Number(id):Number(body.match(/creatureID = (\d+)/)?.[1])
   const drops=[]
   for(const m of body.matchAll(/^([\t]+)i\((\d+)(?:\)|, \{),?\s*-- ([^\n]+)/gm)){
     if(m[1].length!==(kind==='e'?4:3))continue
     const name=m[3].trim().replace(/ \((?:RECIPE!|QS!|Bag|A|H)\)$/,'')
     drops.push({id:+m[2],name,sourceKnown:true,foreverLive:true,provenance:'AllTheThings Forever c36cf7b6',
        faction:m[3].endsWith(' (A)')?'Alliance':m[3].endsWith(' (H)')?'Horde':undefined})
   }
   rows.push({npc,journal:kind==='e'?+id:null,zone:id==='ZONE_DROPS',drops})
 }
 return rows
}
function mergeReports(list,rows,label){
 if(rows.length>1)throw Error('Ambiguous raid identity '+label)
 for(const item of rows[0]?.drops||[]){
   const prior=list.find(x=>x.id===item.id)
   if(prior){
     prior.corroborated=true
     prior.provenance+=' + '+item.provenance
     if(item.faction)prior.faction=item.faction
     if(prior.name!==item.name)prior.alternateName=item.name
   }else{
     console.log('ATT addition',label,item.id,item.name)
     list.push(item)
   }
 }
}
fs.writeFileSync('ToonKit/Licenses/PytteRaidGuide-MIT.txt',guide('LICENSE'))
fs.writeFileSync('ToonKit/Licenses/SpyglassRaids-MIT.txt',spy('LICENSE'))
const data=guide('Data.lua').split(/\r?\n/)
guide('RaidMap.lua')
const map=data.find(l=>l.startsWith('ns.MAPS ='))
const bosses=data.find(l=>l.startsWith('ns.BOSSES =')).split('{id="').slice(1)
const meta={},lootByName={},events={}
const itemNames=new Map(Array.from(data.find(l=>l.startsWith('ns.ITEMS =')).matchAll(/\[(\d+)\]=\{n="([^"]+)"/g),m=>[+m[1],m[2]]))
for(const b of bosses){
 const id=b.split('"')[0], name=b.match(/name="([^"]+)"/)?.[1]
 const p=map.match(new RegExp('\\b'+id+'=\\{([\\d.]+),([\\d.]+),'))
 if(!name||!p)continue
 const drops=b.match(/loot=\{((?:\{\d+,[^}]*\},?)*)\}/)?.[1]||''
 lootByName[name]=Array.from(drops.matchAll(/\{(\d+),/g),m=>+m[1])
 events[name]=Number(b.match(/,encounter=(\d+)/)?.[1])||undefined
 meta[name]={x:+p[1]/802,y:+p[2]/526,short:b.match(/short="([^"]+)"/)[1],wing:b.match(/wing="([^"]+)"/)[1],locked:b.includes('locked=true')}
}
// Only these two entries are explicitly surveyed on Forever build 71346.
const revision='10e1ba4c2b507617440a3b0a7f52ecd519f7766a'
const name='ForeverDungeonRoutes/Data/Entrances.lua'
const localFile='forever-dungeon-routes/'+revision+'/'+name
const input=fs.readFileSync('.sources/content/'+localFile)
m.sources.push({component,localFile,revision,url:'https://raw.githubusercontent.com/Checkov23/ForeverDungeonRoutes/'+revision+'/'+name,license:'GPL-3.0-or-later',sha256:crypto.createHash('sha256').update(input).digest('hex')})
const surveyed=Array.from(input.toString().matchAll(/^\s*(barrowdeeps|hyjalsummit) = \{ map = (\d+), x = ([.\d]+), y = ([.\d]+)/gm),
 ([,k,map,x,y])=>({instance:k==='barrowdeeps'?3052:2981,map:+map,x:+x,y:+y}))
if(surveyed.length!==2)throw Error('Review Forever raid entrances')
const raids=[]
const native=require('./ClientTables.cjs')(m,component,'DungeonEncounter')
function items(list){return list.filter(r=>r.item).map(r=>({id:r.item,name:r.name,sourceKnown:true,foreverLive:true,provenance:'Spyglass Forever · Dec 2026'}))}
for(const [file,size,doors] of [['hyjal_summit',20,[[2482,85.3,33.1]]],['the_barrow_deeps',10,[[2482,70.1,62],[1452,49.8,47]]],['onyxias_lair',40,[[1445,52.9,77.6]]]]){
 const d=JSON.parse(spy('.contribute/data/raids/'+file+'.json'))
 const reports=raidReports(file)
 const slug=file.replaceAll('_','-')
 const entrances=doors.map(([map,x,y])=>{
   const p=surveyed.find(e=>e.instance===d.map&&e.map===map)
   return p?{map,x:p.x,y:p.y}:{map,x:x/100,y:y/100}
 })
 const encounters=d.encounters.map(b=>{
   const pos=meta[b.name]
   if(!pos) console.log('No pin',b.name)
   const loot=items(b.loot)
   for(const id of lootByName[b.name]||[]){
     if(loot.some(r=>r.id===id)||!itemNames.has(id)||pos?.locked)continue
     console.log("Additional report",b.name,id,itemNames.get(id))
     loot.push({id,name:itemNames.get(id),sourceKnown:true,foreverLive:true,provenance:'PytteRaidGuide · Dec 2026'})
   }
   const matches=reports.filter(r=>!r.zone&&(r.npc&&r.npc===b.npc||r.journal===b.id&&(!r.npc||!b.npc)))
   mergeReports(loot,matches,b.name)
   const event=native.find(row=>+row.ID===events[b.name]&&+row.MapID===d.map)
   if(!event)throw Error('Review missing or moved Forever encounter '+b.name)
   return {id:b.id,journalID:matches[0]?.journal||undefined,eventID:+event.ID,eventName:event.Name_lang,eventBuild:71427,name:b.name,npc:b.npc,displayID:b.displayID,instanceID:d.map,loot,position:pos,wing:pos?.wing}
 })
 const pins=file==='the_barrow_deeps'?[...map.matchAll(/\{([\d.]+),([\d.]+),"([^"]+)","[rlbt]"\}/g)].map(([,x,y,name])=>({x:x/802,y:y/526,name})):[]
 const trash=items(d.trash)
 mergeReports(trash,reports.filter(r=>r.zone),slug)
 console.log(slug,encounters.length,encounters.reduce((n,e)=>n+e.loot.length,0),trash.length)
 raids.push({key:slug,slug,name:d.name,instanceID:d.map,size,doors:pins,entrances,entrance:entrances[0],zoneMap:entrances[0].map,kind:'raid',ruleset:'forever',foreverLive:true,source:'Spyglass Forever + PytteRaidGuide',required:60,min:60,max:60,encounters,raidTrash:trash,background:d.background})
}
function lua(v){
 if(Array.isArray(v))return '{'+v.map(lua).join(',')+'}'
 if(typeof v==='object')return '{'+Object.entries(v).filter(([,a])=>a!==undefined).map(([k,a])=>k+'='+lua(a)).join(',')+'}'
 return JSON.stringify(v)
}
fs.writeFileSync('ToonKit/Data/ForeverRaids.lua','local addonName, ns = ...\n-- Generated by tools/Import-Raids.cjs. Forever only. See SOURCES.md.\nns.Data.foreverRaids={\n'+raids.map(lua).join(',\n')+'\n}\nfor _,r in ipairs(ns.Data.foreverRaids) do\n    ns.Data.journals[#ns.Data.journals+1]=r\n    ns.Data.dungeonTrash[r.key]=r.raidTrash\nend\n')
fs.writeFileSync(manifest,(JSON.stringify(m,null,2)+'\n').replaceAll('\n','\r\n'))
fs.mkdirSync('audit',{recursive:true})
const coverage=raids.map(d=>({name:d.name,instance:d.instanceID,zoneDrops:d.raidTrash.length,bosses:d.encounters.map(b=>({
  name:b.name,npc:b.npc,journal:b.journalID||undefined,event:b.eventID,clientName:b.eventName,listed:b.loot.length,
  missing:b.loot.length?undefined:'No direct item listing in Spyglass, Pytte or ATT. Match ENCOUNTER_LOOT_RECEIVED by instance and event.',
  lockedInGuide:b.position?.locked,alsoInATT:b.loot.filter(i=>i.corroborated).length,
  alternateNames:b.loot.filter(i=>i.alternateName).map(i=>[i.id,i.name,i.alternateName])
}))}))
for(const d of coverage)d.unmatchedClientEvents=native.filter(e=>+e.MapID===d.instance&&!d.bosses.some(b=>b.event===+e.ID))
  .map(e=>({id:+e.ID,name:e.Name_lang,reason:'No matched journal boss. Retain event history without assigning drops.'}))
fs.writeFileSync('audit/raids.json',JSON.stringify(coverage,null,2)+'\n')
