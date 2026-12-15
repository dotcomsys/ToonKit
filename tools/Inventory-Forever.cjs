// Offline evidence inventory. Reads files as data without loading addon code.
const fs=require('fs'),path=require('path'),crypto=require('crypto')
process.chdir(path.join(__dirname,'..'))
const read=p=>fs.readFileSync(p,'utf8').replace(/^\uFEFF/,'')
const manifest=JSON.parse(read('ToonKit/SOURCE-MANIFEST.json'))
const sha=bytes=>crypto.createHash('sha256').update(bytes).digest('hex')
const files=dir=>fs.readdirSync(dir,{withFileTypes:true}).flatMap(e=>{
  const p=dir+'/'+e.name
  return e.isFile()?[p]:e.isDirectory()&&!['node_modules','__pycache__','.git'].includes(e.name)?files(p):[]
})
const out='audit'
fs.mkdirSync(out,{recursive:true})
function csv(name,rows){
  const escape=s=>'"'+String(s??'').replaceAll('"','""')+'"'
  fs.writeFileSync(out+'/'+name+'.csv',rows.map(row=>row.map(escape).join(',')).join('\n')+'\n')
}
const evidence=[['component','path','revision','license','source','sha256','local evidence','missing metadata','project license','project notice']]
const holds=[['path','revision','reason','required evidence','sha256']]
const hashes=new Map(),paths=new Map()
for(const r of require('./SourceEvidence.cjs')(manifest.sources)){
  const p=(r.localFile||(r.repository?r.repository.split('/').pop()+'/'+r.file:'sixty-books.json')).replaceAll('\\','/')
  const candidates=[p,'.by-sha256/'+r.sha256+'/'+p]
  let status='missing'
  if(!path.isAbsolute(p)&&!p.split('/').includes('..')&&/^[\da-f]{64}$/i.test(r.sha256||'')){
    for(const name of candidates){
      const f='.sources/content/'+name
      if(!fs.existsSync(f)||!fs.statSync(f).isFile())continue
      if(!hashes.has(f))hashes.set(f,sha(fs.readFileSync(f)))
      status=hashes.get(f)===r.sha256.toLowerCase()?'matched':'different bytes'
      if(status==='matched')break
    }
  }else status='no usable pin'
  const missing=['revision','component','license','url','sha256'].filter(k=>!r[k]&&!(k==='license'&&r.projectLicense))
  if(r.distribution==='blocked'||r.license==='NOASSERTION')missing.push('redistribution')
  if(r.distribution==='restricted')missing.push('restrictedExport')
  if(missing.length||status!=='matched'){
    const needed=status!=='matched'?'Restore exact pinned input':
      r.distribution==='restricted'?'Separate licensed data from excluded text/art and review both archives':
      /(?:-tree|\/tree)\.json$/.test(p)?'Repository metadata only. Obtain reuse terms or replace with original recorded revision facts':
      'Obtain redistribution grant or replace derived data and remove dependency'
    holds.push([p,r.revision,r.reason||missing.join(' ')||status,needed,r.sha256])
  }
  evidence.push([r.component,p,r.revision,r.license,r.url,r.sha256,status,missing.join(' '),r.projectLicense,r.licenseEvidence])
  const prior=paths.get(p)||[]
  prior.push(r);paths.set(p,prior)
}
csv('inputs',evidence)
csv('release-holds',holds)
csv('shared-inputs',[['path','references','distinct recorded hashes','components'],...[...paths].filter(([,rows])=>rows.length>1)
  .map(([p,rows])=>[p,rows.length,new Set(rows.map(r=>r.sha256).filter(Boolean)).size,[...new Set(rows.map(r=>r.component||'unclassified'))].join(' / ')])])
const modules=[['file','bytes','sha256','load position','direct dataset names','shared core calls','referenced output files']]
const addons=fs.readdirSync('.').filter(n=>n.startsWith('ToonKit')&&fs.existsSync(n+'/'+n+'.toc'))
const loaded=new Map()
for(const root of addons){
  const rows=read(root+'/'+root+'.toc').split(/\r?\n/).map(r=>r.trim()).filter(r=>r&&!r.startsWith('#'))
  rows.forEach((row,i)=>loaded.set(root+'/'+row.replaceAll('\\','/'),i+1))
}
function names(text,regex){return [...new Set([...text.matchAll(regex)].map(m=>m[1]))].sort().join(' ')}
for(const p of [...addons.flatMap(files),...files('tools')].sort()){
  if(!/\.(lua|toc|xml|py|ps1|cjs|js)$/i.test(p))continue
  const bytes=fs.readFileSync(p),s=bytes.toString()
  modules.push([p,bytes.length,sha(bytes),loaded.get(p)||'',names(s,/\bns\.Data\.(\w+)/g),
    names(s,/\bns\.Forever\.(\w+)/g),p.startsWith('tools/')?names(s,/\b([\w-]+\.lua)\b/g):''])
}
csv('modules',modules)
const summary={revision:manifest.catalogRevision,modules:modules.length-1,tocEntries:loaded.size,
  inputRecords:evidence.length-1,distinctPaths:paths.size,byStatus:{},missingFields:{}}
for(const row of evidence.slice(1)){
  summary.byStatus[row[6]]=(summary.byStatus[row[6]]||0)+1
  for(const field of row[7].split(' ').filter(Boolean))summary.missingFields[field]=(summary.missingFields[field]||0)+1
}
fs.writeFileSync(out+'/inventory.json',JSON.stringify(summary,null,2)+'\n')
console.log(summary)
