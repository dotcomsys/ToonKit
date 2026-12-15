// Exact Forever CSV snapshots. Quoted, multiline fields occur in taxi names.
const fs=require('fs'),crypto=require('crypto')
module.exports=function table(manifest,component,name){
  const revision='1.60.1.71427'
  const localFile='network/'+revision+'/'+name+'.csv'
  const data=fs.readFileSync('.sources/content/'+localFile)
  const sha256=crypto.createHash('sha256').update(data).digest('hex')
  const previous=manifest.sources.find(r=>r.localFile===localFile)
  if(previous&&previous.sha256!==sha256)throw Error('Changed client table '+name)
  if(!previous)manifest.sources.push({localFile,component,revision,sha256,
    url:'https://wago.tools/db2/'+name+'/csv?build='+revision,license:'NOASSERTION',distribution:'blocked'})
  const csv=data.toString().replace(/^\uFEFF/,'').trimEnd()+'\n'
  const rows=[]
  let fields=[],header,quoted=false,value=''
  for(let i=0;i<csv.length;i++){
    const ch=csv[i]
    if(ch==='"'){
      if(quoted&&csv[i+1]==='"'){value+='"';i++}
      else quoted=!quoted
    }else if(!quoted&&(ch===','||ch==='\n')){
      fields.push(value);value=''
      if(ch===',')continue
      if(!header)header=fields
      else {
        if(header.length!==fields.length)throw Error('Bad client row in '+name)
        rows.push(Object.fromEntries(header.map((k,j)=>[k,fields[j]])))
      }
      fields=[]
    }else if(ch!=='\r')value+=ch
  }
  if(quoted||!header?.includes('ID')||!rows.length)throw Error('Incomplete client table '+name)
  return rows
}
