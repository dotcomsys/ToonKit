// Build the redistributable profile in isolation. Never mutate the development
// checkout. A newly blocked input, even a revision of an old hold, fails closed.
const fs=require('node:fs'), path=require('node:path'), crypto=require('node:crypto')
const {execFileSync}=require('node:child_process')
const review=require('./ResearchOnly.json')
const rejected=new Set(Object.values(review))
const replaced=new Set([
  'ProfessionLeveling','TalentEffects','TalentIdentities','Talents','TalentPaths',
  'GearProficiencies','ForeverAdviceFacts','ReagentUses','RecipeTeachingItems',
  'RecipeReferences','RecipeThresholds','PublishedProfessionPlans','EncounterOrder',
  'TravelAtlas','SourceIndex','Distribution'
].map(name=>'Data/'+name+'.lua'))
const digest=b=>crypto.createHash('sha256').update(b).digest('hex')
const devPath=r=>(r.localFile||(r.repository?r.repository.split('/').pop()+'/'+r.file:'sixty-books.json')).replaceAll('\\','/')
function split(manifest){
  if(manifest.ruleset!=='forever'||manifest.interface!==16001||!manifest.sources?.length)throw Error('Expected Forever interface 16001')
  if(manifest.profile!=='redistributable')throw Error('Expected reviewed distribution profile')
  for(const r of manifest.sources){
    const rel=devPath(r)
    if(rel.includes(':')||rel.split('/').some(p=>!p||p==='.'||p==='..')||!/^[a-f0-9]{64}$/.test(r.sha256))throw Error('Invalid pin '+rel)
    if(Object.hasOwn(review,rel)||rejected.has(r.sha256)||['restricted','blocked'].includes(r.distribution)||r.license==='NOASSERTION')
      throw Error('Unresolved redistribution evidence for '+rel)
  }
  return manifest.sources
}
function build(root,stage,refresh=false){
  const read=rel=>fs.readFileSync(path.join(root,rel))
  const json=rel=>JSON.parse(read(rel).toString().replace(/^\uFEFF/,''))
  const original=json('ToonKit/SOURCE-MANIFEST.json')
  const sources=split(original)
  const dest=rel=>path.join(stage,rel)
  function write(rel,b){
    if(rejected.has(digest(b)))throw Error('Held bytes '+rel)
    fs.mkdirSync(path.dirname(dest(rel)),{recursive:true})
    fs.writeFileSync(dest(rel),b)
  }
  const loaded=new Set()
  function copy(rel){
    for(const f of fs.readdirSync(path.join(root,rel),{withFileTypes:true})){
      const p=rel+'/'+f.name
      if(f.name.startsWith('.'))continue
      if(f.isSymbolicLink())throw Error('Unexpected link '+p)
      if(f.isDirectory()){copy(p);continue}
      if(!f.isFile())throw Error(p)
      if(p==='ToonKit/SOURCE-MANIFEST.json')continue
      if(p.startsWith('ToonKit/')&&replaced.has(p.slice(8))){
        if(!['ToonKit/Data/TravelAtlas.lua','ToonKit/Data/SourceIndex.lua','ToonKit/Data/Distribution.lua'].includes(p))
          throw Error('Retired data file '+p)
        continue
      }
      if(!p.startsWith('Branding/')){
        if(p.endsWith('.lua')&&!loaded.has(p))throw Error('Unlisted Lua file '+p)
        if(!/\.(?:lua|md|txt|toc|tga)$/.test(p)&&p!=='ToonKit/Licenses/Polestar-WalkingTerrain-LICENSE')throw Error('Unexpected addon file '+p)
      }else if(!p.endsWith('.png'))throw Error('Unexpected branding file '+p)
      write(p,read(p))
    }
  }
  for(const dir of ['ToonKit','ToonKit_WalkingEngine','ToonKit_WalkingEK','ToonKit_WalkingKalimdor','ToonKit_WalkingZephras','Branding']){
    if(dir!=='Branding'){
      const toc=read(dir+'/'+dir+'.toc').toString()
      for(const line of toc.split(/\r?\n/).map(x=>x.trim()).filter(x=>x&&!x.startsWith('#'))){
        const file=dir+'/'+line.replaceAll('\\','/')
        if(loaded.has(file)||!file.endsWith('.lua')||file.includes('..')||file.includes(':'))throw Error('Unexpected TOC entry '+file)
        loaded.add(file)
      }
    }
    copy(dir)
  }
  for(const f of fs.readdirSync(path.join(root,'tools'),{withFileTypes:true})){
    if(f.isFile()&&/\.(cjs|py|ps1|json)$/.test(f.name))write('tools/'+f.name,read('tools/'+f.name))
  }
  // Only the exact input bytes that will accompany the runtime are accessible
  // to importers. In particular no raw GitHub API tree or client CSV is copied.
  const prefix='.sources/content/'
  const seen=new Map()
  for(const r of sources){
    const rel=devPath(r), unique='.by-sha256/'+r.sha256+'/'+rel
    let found
    for(const name of [rel,unique]){
      if(!fs.existsSync(path.join(root,prefix,name)))continue
      const b=read(prefix+name)
      if(digest(b)===r.sha256){found=b;break}
    }
    if(!found)throw Error('Missing or modified pinned bytes '+rel+' '+r.sha256)
    const key=rel.toLowerCase()
    const canonical=path.join(root,prefix,rel)
    const useVariant=(seen.has(key)&&seen.get(key)!==r.sha256)||
      fs.existsSync(canonical)&&digest(read(prefix+rel))!==r.sha256
    write(prefix+(useVariant?unique:rel),found)
    if(!useVariant)seen.set(key,r.sha256)
  }
  write('ToonKit/SOURCE-MANIFEST.json',JSON.stringify(original,null,2)+'\n')
  function run(script,...args){
    execFileSync(process.execPath,['tools/'+script+'.cjs',...args],{cwd:stage,stdio:['ignore','ignore','inherit']})
  }
  run('Distribution',stage)
  run('ProductionRecipes')
  run('Import-Travel','--licensed')
  run('Refresh-SourceIndex')
  run('Import-FlightRevisions','--check')
  run('Import-WowheadTalents','--check')
  run('Import-TalentGuides','--check')
  run('Distribution',stage)
  for(const rel of loaded){
    if(!fs.existsSync(dest(rel)))throw Error('Missing module '+rel)
    if(!refresh&&!read(rel).equals(fs.readFileSync(dest(rel))))throw Error('Regenerate '+rel+' before packaging')
  }
  for(const file of ['Data/TravelAtlas.lua','Data/SourceIndex.lua','Data/Distribution.lua']){
    if(!loaded.has('ToonKit/'+file))throw Error('Missing load point '+file)
  }
  return stage
}
if(require.main===module){
  const root=path.resolve(__dirname,'..')
  const dir=process.env.RUNNER_TEMP||path.join(root,'.sources')
  fs.mkdirSync(dir,{recursive:true})
  const stage=fs.mkdtempSync(path.join(dir,'tk-'))
  const refresh=process.argv.includes('--refresh')
  let ready=false
  try{
    build(root,stage,refresh)
    if(refresh){
      for(const name of ['TravelAtlas','SourceIndex','Distribution']){
        const file='ToonKit/Data/'+name+'.lua'
        fs.copyFileSync(path.join(stage,file),path.join(root,file))
      }
      console.log('Rebuilt and checked travel, source index and profession guides')
    }else process.stdout.write(stage+'\n')
    ready=true
  }finally{
    if((refresh||!ready)&&path.dirname(stage)===path.resolve(dir)&&/^tk-[a-zA-Z0-9]{6}$/.test(path.basename(stage)))
      fs.rmSync(stage,{recursive:true,force:false})
  }
}
module.exports={split,build,replaced}
