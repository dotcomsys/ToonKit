// Preserve the source records as imported. Resolve omitted fields for
// the inventory and runtime summaries using the exact pinned revision.
const fs=require('fs'),path=require('path'),crypto=require('crypto')
const defaultRoot=path.resolve(__dirname,'..')
function local(row){
  return (row.localFile||(row.repository?row.repository.split('/').pop()+'/'+row.file:'sixty-books.json')).replaceAll('\\','/')
}
function repo(r){return r.repository||r.url?.match(/^https:\/\/github\.com\/([^/]+\/[^/]+)\/blob\//)?.[1]||
  r.url?.match(/^https:\/\/raw\.githubusercontent\.com\/([^/]+\/[^/]+)\//)?.[1]}
function resolve(rows,checkout=defaultRoot){
  const root=path.resolve(checkout,'.sources/content')
  rows=rows.map(row=>{
    if(row.revision)return row
    const pin=row.url?.match(/^https:\/\/raw\.githubusercontent\.com\/[^/]+\/[^/]+\/([a-f0-9]{40})\//)
    if(pin)return {...row,revision:pin[1]}
    if(/^refresh-metadata\/[\w-]+-tree\.json$/.test(local(row))){
      const file=path.join(root,local(row))
      if(!fs.existsSync(file))return row
      const bytes=fs.readFileSync(file)
      if(crypto.createHash('sha256').update(bytes).digest('hex')!==row.sha256)return row
      const {sha,url}=JSON.parse(bytes)
      if(/^[a-f0-9]{40}$/.test(sha)&&url?.endsWith('/git/trees/'+sha))
        return {...row,revision:sha,url:url+'?recursive=1'}
    }
    return row
  })
  const licenses=new Map()
  for(const row of rows){
    const name=local(row)
    if(!name.endsWith('/LICENSE')||!repo(row)||!row.revision||!row.sha256)continue
    const file=path.resolve(root,name)
    if(!file.startsWith(root+path.sep)||!fs.existsSync(file))continue
    const bytes=fs.readFileSync(file)
    if(crypto.createHash('sha256').update(bytes).digest('hex')!==row.sha256)continue
    const notice=bytes.toString()
    const license=/^MIT License\s/.test(notice)?'MIT':
      /^Polestar\s/.test(notice)&&notice.includes('Foundation, version 3.')?'GPL-3.0-only':null
    if(license)licenses.set(repo(row)+'@'+row.revision,{license,name})
  }
  return rows.map(row=>{
    const r={...row,localFile:local(row)}
    const project=repo(r)
    if(!r.url&&project&&r.file&&/^[a-f0-9]{40}$/.test(r.revision))
      r.url='https://github.com/'+project+'/blob/'+r.revision+'/'+r.file.split('/').map(encodeURIComponent).join('/')
    const notice=licenses.get(project+'@'+r.revision)
    if(!r.license&&notice){
      r.projectLicense=notice.license
      r.licenseEvidence=notice.name
    }
    if(!r.revision)r.revision=r.localFile.match(/\b1\.60\.1\.\d{5}\b/)?.[0]||r.version
    if(!r.component)r.component=project||r.localFile.split('/')[0]
    if(['sixty-books.json','talentsforever-data.json','blizzard-announced-dungeons.json'].includes(r.localFile)){
      const bytes=fs.readFileSync(path.join(root,r.localFile))
      if(crypto.createHash('sha256').update(bytes).digest('hex')!==r.sha256)throw Error('Review changed evidence '+r.localFile)
      const facts=JSON.parse(bytes)
      r.revision=facts.updated||facts.generated||facts.retrieved
      r.revisionKind=facts.retrieved?'retrieval date':'source snapshot date'
      if(['CC BY 4.0','CC-BY-4.0'].includes(facts.license)){
        r.license='CC BY 4.0'
        r.attribution=facts.attribution
        r.licenseUrl='https://creativecommons.org/licenses/by/4.0/'
        r.distribution='restricted'
        r.reason='Data license excludes Blizzard text and artwork. Do not bundle the raw export without review.'
      }
    }
    if(!r.revision&&/^[a-f0-9]{64}$/i.test(r.sha256)){
      r.revision='sha256:'+r.sha256
      r.revisionKind='content snapshot only'
    }
    if((!r.license||r.license==='NOASSERTION')&&!r.projectLicense){
      r.license='NOASSERTION'
      r.distribution='blocked'
      r.reason='No redistribution grant recorded for this snapshot'
    }
    return r
  })
}
module.exports=resolve
