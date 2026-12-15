// Offline checks of the distribution boundary and its negative cases.
const assert=require('node:assert/strict')
const {split}=require('../tools/Prepare-Distribution.cjs')
const original=require('../ToonKit/SOURCE-MANIFEST.json')
const excluded=require('../tools/ResearchOnly.json')
const clean=split(original)
assert.equal(clean.length,original.sources.length)
assert.equal(Object.keys(excluded).length,36)
assert(clean.some(r=>r.component==='polestar-professions'))
assert(clean.some(r=>r.component==='travel-geometry'))
assert(clean.some(r=>r.component==='flight-revisions'))
for(const item of require('../tools/SourceEvidence.cjs')(clean)){
  assert(!Object.hasOwn(excluded,item.localFile))
  assert(!Object.values(excluded).includes(item.sha256))
  assert(item.license||item.projectLicense)
}
function extra(r){return {...original,sources:[...original.sources,r]}}
const first=Object.keys(excluded)[0]
assert.throws(()=>split(extra({...clean[0],localFile:first})),/Unresolved/)
assert.throws(()=>split(extra({...clean[0],localFile:'b.json',sha256:excluded[first]})),/Unresolved/)
assert.throws(()=>split(extra({...clean[0],license:'NOASSERTION'})),/Unresolved/)
assert.throws(()=>split(extra({...clean[0],distribution:'blocked'})),/Unresolved/)
assert.throws(()=>split(extra({...clean[0],localFile:'../outside'})),/Invalid pin/)
assert.throws(()=>split({...original,profile:'research'}),/profile/)
assert.deepEqual(split({...original,profile:'redistributable',sources:clean}),clean)
console.log('Reviewed '+original.sources.length+' pins, retained '+clean.length+' and rejected new, renamed and revised holds')
