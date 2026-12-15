// Offline adaptation of the MIT-licensed declarative guide tables.
const fs=require('fs'),path=require('path'),crypto=require('crypto')
process.chdir(path.join(__dirname,'..'))
const revision='48fc3f91610e26c94ffa8fceface176f7d332830'
const localFile='fresh/WoWForeverBuilds-Addon/'+revision+'/Guides.lua'
const bytes=fs.readFileSync('.sources/content/'+localFile)
const source=bytes.toString().replace(/\r/g,'')
const lines=['local addonName, ns = ...','-- WoW Forever Builds, MIT. See Licenses/WoWForeverBuilds-MIT.txt.',
  '-- Source indices are never native trait IDs.','ns.Data.referenceTalents={']
const guides=new Map()
let target='trees',count=0,token
for(const line of source.split('\n')){
  const header=line.match(/^  ([A-Z]+) = /)
  if(header) token=header[1]
  if(line==='ns.guides = {'){target='guides';lines.push('}','ns.Data.referenceBuilds={');continue}
  if(/^  ([A-Z]+ = \{|\},)$/.test(line)){lines.push(line);continue}
  if(target==='trees' && line.startsWith('    { name = ')){
    const [,name]=line.match(/^    \{ name = "([^"]+)"/)
    const nodes=[...line.matchAll(/\{ "([^"]+)", (\d+), (\d+), (\d+) \}/g)]
    lines.push('    {name='+JSON.stringify(name)+','+nodes.map(([,n,r,c,m])=>'{'+JSON.stringify(n)+','+r+','+c+','+m+'}').join(',')+'},')
  }
  if(target==='guides' && line.startsWith('    { id = ')){
    const [,id,title,spec,kind,start,end,order]=line.match(/id = "([\w-]+)", title = "(.*?)", spec = "([^"]+)", kind = "([^"]+)", from = (\d+), to = (\d+), order = "([a-z0-9]+)"/)
    const signature=JSON.stringify([token,title,spec,kind,start,end,order])
    if(guides.has(id)){
      if(guides.get(id)!==signature) throw Error("Conflicting Forever talent guide "+id)
      continue
    }
    guides.set(id,signature)
    const clean=title.replace(/[–—]/g,'-').replace(/[’]/g,"'").replace(/[^ -~]/g,'')
    lines.push('    {id="'+id+'",title='+JSON.stringify(clean)+',spec="'+spec+'",kind="'+kind+'",from='+start+',to='+end+',order="'+order+'"},')
    count++
  }
}
lines.push('}','')
fs.writeFileSync('ToonKit/Data/BuildGuides.lua',lines.join('\n'))
const file='ToonKit/SOURCE-MANIFEST.json'
const manifest=JSON.parse(fs.readFileSync(file,'utf8'))
manifest.counts.publishedTalentOrders=count
manifest.sources=manifest.sources.filter(r=>r.localFile!==localFile)
manifest.sources.push({component:'talent-guides',revision,localFile,license:'MIT',url:'https://github.com/Boco10/WoWForeverBuilds-Addon/blob/'+revision+'/Guides.lua',sha256:crypto.createHash('sha256').update(bytes).digest('hex')})
fs.writeFileSync(file,(JSON.stringify(manifest,null,2)+'\n').replaceAll('\n','\r\n'))
console.log('Imported Forever guide orders',count)
