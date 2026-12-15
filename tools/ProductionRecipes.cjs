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
const output=[
  'local addonName, ns = ...',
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
  const guide=JSON.parse(fs.readFileSync(file))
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
output.push('}',
  'local index=data.reagentRecipeIndex',
  'for skill,steps in pairs(data.publishedProfessionPlans) do',
  '    local name=index.skills[skill].profession',
  '    for _,step in ipairs(steps) do',
  '        for item in pairs(step.materials or {}) do',
  '            local row=index.references[item] or {}',
  '            index.references[item]=row',
  '            row[name]=row[name] or {}',
  '            row[name][step.spell]=true',
  '        end',
  '    end',
  'end','')
fs.writeFileSync(path.join(__dirname,'../ToonKit/Data/Distribution.lua'),output.join('\n'))
