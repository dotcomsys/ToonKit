// Reproduce the distribution's independent guide and runtime indexes.
// Use Polestar's authored default paths. Never turn a shopping estimate into
// a learned recipe, a skill-up range or a client build observation.
const fs=require('node:fs'), path=require('node:path')
const skills=require('./ForeverProfessions.json')
const manifest=require('../ToonKit/SOURCE-MANIFEST.json')
if(manifest.profile!=='redistributable')throw Error('Run via Prepare-Distribution.cjs')
const q=JSON.stringify
function id(x){
  if(!Number.isSafeInteger(x)||x<=0)throw Error('Invalid guide value '+x)
  return x
}
function* defaults(rows){
  for(const row of rows){
    if(row.fork){
      const options=row.ways.filter(w=>!w.plans?.length)
      if(options.length!==1)throw Error('Ambiguous guide branch '+row.fork)
      // A default branch can end before the cap. Show its documented full
      // alternative and its required pattern in that case.
      const end=w=>w.route.at(-1).to
      const candidate=row.ways.find(w=>end(w)>end(options[0]))
      const branch=candidate||options[0]
      for(const step of defaults(branch.route))yield candidate&&!step.make ? {...step,pattern:branch.plans[0]} : step
    }else yield row
  }
}
function pinned(record){
  const bytes=fs.readFileSync(path.join(__dirname,'../.sources/content',record.localFile))
  if(require('node:crypto').createHash('sha256').update(bytes).digest('hex')!==record.sha256)
    throw Error('Changed source '+record.localFile)
  return bytes.toString('utf8')
}
const pins=manifest.sources.filter(r=>r.component==='foreverdb-recipes')
if(pins.length!==1||pins[0].build!=='1.60.1.71346'||pins[0].license!=='GPL-3.0-only with section 7(b) attribution')
  throw Error('Missing reviewed ForeverDB projection')
const [credit,projection]=pinned(pins[0]).split('\n')
const catalog=JSON.parse(projection)
if(!credit.startsWith('-- Data: ForeverDB.net (https://foreverdb.net), build 1.60.1.71346.')||catalog.build!==71346)
  throw Error('Missing ForeverDB credit or build')
const output=[
  'local addonName, ns = ...',
  credit,
  '-- Adapted by ToonKit. Catalog links only. See Licenses/ForeverDB.net/NOTICE.txt.',
  '-- Polestar profession routes (GPL-3.0-only). See SOURCE-MANIFEST.json.',
  'local data=ns.Data',
  'data.distributionProfile=true',
  'data.encounterOrder={}',
  'for instance,guide in pairs(data.editorial.encounters) do',
  '    local order={}',
  '    for i,id in ipairs(guide.order) do order[id]=i end',
  '    data.encounterOrder[instance]=order',
  'end',
  'data.recipeThresholds={rows={}}',
  'data.recipeTeachingItems={spells={}}',
  'data.recipeReferences={}',
  'data.recipeTrainerAliases={}',
  'data.recipeUnverifiedOutputs={}',
  'data.reagentRecipeIndex={native=true,items={},amounts={},references={},names={},ranks={},batch={},automatic={},excluded={},skills={'
]
for(const [name,line] of Object.entries(skills))output.push('    ['+id(line)+']={name='+q(name)+',profession='+q(name)+'},')
output.push('}}','data.publishedProfessionPlans={')
const seen=new Set()
for(const r of manifest.sources.filter(x=>x.component==='polestar-professions')){
  const file=path.join(__dirname,'../.sources/content',r.localFile)
  const guide=JSON.parse(pinned(r))
  const line=id(skills[guide.profession])
  if(seen.has(line)||r.license!=='GPL-3.0-only')throw Error('Unexpected guide '+file)
  seen.add(line)
  output.push('    ['+line+']={')
  let cursor=1
  for(const row of defaults(guide.sections.flatMap(s=>s.route))){
    // Preparatory sub-crafts are listed with the next step. They are not
    // independent skill-ups and must never inflate the shopping list.
    if(row.disenchant)continue // optional alternative to the same 2-20 enchant
    if(row.make){
      output.push('        {task="prepare",first='+cursor+',last='+cursor+',spell='+id(row.make)+',crafts='+id(row.count)+'},')
      continue
    }
    if(row.from!==cursor||id(row.to)<=cursor)throw Error(file+' gap '+cursor+' '+q(row))
    cursor=row.to
    const span='        {first='+row.from+',last='+cursor+','
    {
      const mats=Object.entries(row.mats).map(([item,n])=>'['+id(+item)+']='+id(n)).join(',')
      if(!mats)throw Error('Empty requirements '+file)
      output.push(span+(row.keep?'keep=true,':'')+(row.pattern?'teaching='+id(row.pattern)+',':'')+'polestar=true,spell='+id(row.recipe)+',crafts='+id(row.count)+',materials={'+mats+'}},')
    }
  }
  if(cursor!==300)throw Error('Incomplete route '+file)
  output.push('    },')
}
if(seen.size!==8)throw Error('Expected eight Forever guides')
// The same pinned Forever campaign also has alternate branches, sub-crafts,
// gathering professions and actual spell labels. Read only typed craft goals,
// never step prose, batch totals or the user's current skill.
const sources=manifest.sources.filter(r=>r.component==='polestar-campaign'&&r.localFile.endsWith('/addon/Polestar_Guides/Guides.lua'))
if(sources.length!==1||sources[0].license!=='GPL-3.0-only')throw Error('Missing pinned Polestar campaign')
const guide=pinned(sources[0])
const records=new Map()
for(const row of guide.replaceAll('\\"','"').split('\\n')){
  if(!row.includes('t = "craft"'))continue
  const parts=row.match(/t = "craft", spell = (\d+), spellName = "([^"]+)", .*?skillLine = (\d+), .*?reagents = \{ (.+?) \} \}/)
  if(!parts)throw Error('Unrecognized Polestar craft goal')
  const spell=id(+parts[1]),line=id(+parts[3]),name=parts[2]
  if(!Object.values(skills).includes(line)||/[\\|\x00-\x1f]/.test(name))throw Error('Invalid recipe identity '+spell)
  const mats=parts[4].split(' }, ').map(slot=>{
    const match=slot.match(/^\{ item = (\d+), itemName = "[^"]+", count = [1-9]\d*$/)
    if(!match)throw Error('Unsupported material in craft '+spell)
    return id(+match[1])
  }).sort((a,b)=>a-b)
  const entry={line,name,mats}
  if(records.has(spell)&&q(records.get(spell))!==q(entry))throw Error('Conflicting guide recipe '+spell)
  records.set(spell,entry)
}
if(!records.size)throw Error('No guide recipes')
function validName(name){
  if(typeof name!=='string'||!name.trim()||/[\\|\x00-\x1f\x7f]/.test(name))throw Error('Unsafe label '+name)
  return q(name)
}
const allSkills=new Set(Object.values(skills))
const seenSpells=new Set(),materials=new Set(),extra=[]
for(const [spell,line,name,mats] of catalog.recipes){
  if(!allSkills.has(line)||seenSpells.has(id(spell))||!mats.length)throw Error('Bad catalog entry '+spell)
  validName(name)
  seenSpells.add(spell)
  for(const [i,item] of mats.entries()){
    if(i&&item<=mats[i-1])throw Error('Duplicate or unsorted material '+spell)
    materials.add(id(item))
  }
  const prior=records.get(spell)
  if(prior){
    if(line!==prior.line||q(mats)!==q(prior.mats))throw Error('Review guide/catalog mismatch '+spell)
    continue // Retain the authored guide label and origin exactly once.
  }
  extra.push([spell,line,validName(name),...mats])
}
if(extra.length!==2031||materials.size!==538)throw Error('Unexpected ForeverDB coverage')
const editorials=manifest.sources.filter(r=>r.component==='toonkit-craft-notes')
if(editorials.length!==1||editorials[0].license!=='GPL-3.0-only')throw Error('Expected ToonKit recipe notes')
const notes=JSON.parse(pinned(editorials[0]))
if(notes.ruleset!=='forever')throw Error('Incorrect recipe ruleset')
const special=[]
for(const [spell,line,name,mats,origin] of notes.recipes){
  if(!['Quest craft','Unconfirmed'].includes(origin)||!allSkills.has(line)||seenSpells.has(id(spell)))
    throw Error('Review craft note '+spell)
  if(!mats.length||new Set(mats).size!==mats.length)throw Error('Check craft ingredients '+spell)
  seenSpells.add(spell)
  for(const item of mats){
    if(!notes.names[id(item)]&&!catalog.names[item])throw Error('Unknown ingredient '+item)
    materials.add(item)
  }
  special.push([q(origin),spell,line,validName(name),...mats])
}
output.push('}',
  'local index=data.reagentRecipeIndex',
  '-- Informational uses only. Native confirmation and craft quantities stay separate.',
  'index.guideSkills={}',
  'index.catalogSkills={}',
  'index.catalogBuild='+catalog.build,
  'index.materialNames={')
for(const [item,name] of Object.entries({...catalog.names,...notes.names})){
  if(!materials.has(id(+item)))throw Error('Unreferenced material '+item)
  output.push('    ['+item+']='+validName(name)+',')
}
output.push('}',
  'local function register(source,spell,skill,name,...)',
  '    local skills=source==true and index.guideSkills or index.catalogSkills',
  '    skills[spell]=skill',
  '    index.names[spell]=name',
  '    local profession=index.skills[skill].profession',
  '    for _,item in ipairs({...}) do',
  '        local row=index.references[item] or {}',
  '        index.references[item]=row',
  '        row[profession]=row[profession] or {}',
  '        row[profession][spell]=source',
  '    end',
  'end',
  'local function guide(...) register(true,...) end',
  'local function catalog(...) register("Catalog",...) end')
for(const [spell,{line,name,mats}] of [...records].sort(([a],[b])=>a-b)){
  output.push('guide('+[spell,line,q(name),...mats].join(',')+')')
}
output.push('-- Earlier Forever catalog references. Never use these as learned spells or quantities.')
for(const row of extra)output.push('catalog('+row.join(',')+')')
output.push('-- ToonKit field notes. Quest crafts and uncertain learning sources are references only.')
for(const row of special)output.push('register('+row.join(',')+')')
const notesPin=manifest.sources.filter(r=>r.component==='foreverdb-craft-details')
if(notesPin.length!==1||notesPin[0].license!==pins[0].license||notesPin[0].revision!==pins[0].revision)throw Error('Missing detail source')
const [label,raw]=pinned(notesPin[0]).split('\n')
const reference=JSON.parse(raw)
if(label!==credit||reference.build!==catalog.build||reference.entries.length!==catalog.recipes.length)throw Error('Check provenance')
output.push('-- Read-only earlier build references. Never feed live shopping.','index.craftNotes={')
for(const [i,[spell,product,skill,yellow,green,gray,teaching,amounts,tools,trainer]] of reference.entries.entries()){
  const base=catalog.recipes[i]
  if(spell!==base[0]||q(amounts.map(pair=>pair[0]).sort((a,b)=>a-b))!==q(base[3]))throw Error('Ingredient mismatch '+spell)
  const fields={product,skill,yellow,green,gray,teaching}
  const extra=Object.entries(fields).filter(([,value])=>value>0).map(([k,v])=>k+'='+id(v)+',').join('')
  if(tools)validName(tools)
  if(typeof trainer!=='boolean'||typeof tools!=='string')throw Error('Invalid tool or trainer evidence')
  const evidence=(tools?'tools='+q(tools)+',':'')+(trainer?'trainer=true,':'')
  output.push('    ['+id(spell)+']={'+extra+evidence+'ingredients={'+amounts.map(([item,n])=>'['+id(item)+']='+id(n)).join(',')+'}},')
}
output.push('}','')
fs.writeFileSync(path.join(__dirname,'../ToonKit/Data/Distribution.lua'),output.join('\n'))
