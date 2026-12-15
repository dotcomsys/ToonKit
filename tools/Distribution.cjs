// Shared preflight for archive creation and publishing. No network access.
const fs=require('fs'),path=require('path')
const root=path.resolve(process.argv[2]||path.join(__dirname,'..'))
const file=path.join(root,'ToonKit/SOURCE-MANIFEST.json')
const manifest=JSON.parse(fs.readFileSync(file,'utf8').replace(/^\uFEFF/,''))
if(manifest.ruleset!=='forever'||!manifest.sources?.length)throw Error('Missing Forever source manifest')
const blockers=[]
for(const r of require('./SourceEvidence.cjs')(manifest.sources,root)){
  if(!r.localFile||path.isAbsolute(r.localFile)||r.localFile.split('/').includes('..')||
     !/^[a-f0-9]{64}$/i.test(r.sha256||'')||['blocked','restricted'].includes(r.distribution)||r.license==='NOASSERTION'||
     !(r.license||r.projectLicense)||!r.revision||!r.url||!r.sha256)blockers.push(r.localFile)
}
if(blockers.length){
  console.error('Unresolved redistribution evidence for '+blockers.length+' source records. See audit/inputs.csv.')
  for(const name of blockers)console.error(name)
  process.exitCode=1
}
