// Original ToonKit UI glyphs. Coordinates in a 32-unit square, Y down.
const fs=require("fs"),path=require("path")
const colors={Cave:[255,202,91],Crypt:[213,167,255],Exit:[102,247,168],Gate:[106,218,255],Road:[255,219,126],Turn:[255,218,105],Wing:[155,230,255],Rim:[241,197,119],Mask:[255,255,255]}
colors.Boat=[112,222,255]
const glyphs={
 Boat:[[[5,19],[27,19],[22,25],[10,25]],[[15,5],[15,17],[7,17]],[[17,6],[25,17],[17,17]]],
 Cave:[[[4,23],[8,14],[14,8],[19,8],[25,15],[28,23],[21,23],[20,17],[17,14],[14,15],[11,19],[11,23]]],
 Crypt:[[[7,24],[7,21],[9,21],[9,12],[11,9],[14,7],[18,7],[21,9],[23,12],[23,21],[25,21],[25,24]]],
 Exit:[[[6,14],[18,14],[13,9],[16,6],[26,16],[16,26],[13,23],[18,18],[6,18]]],
 Gate:[[[6,24],[6,9],[9,9],[9,12],[12,12],[12,8],[20,8],[20,12],[23,12],[23,9],[26,9],[26,24],[20,24],[20,17],[18,15],[14,15],[12,17],[12,24]]],
 Road:[[[14,26],[14,17],[7,17],[4,13],[7,9],[14,9],[14,6],[18,6],[18,9],[24,9],[28,13],[24,17],[18,17],[18,26]]],
 Wing:[[[5,8],[27,8],[24,13],[12,13],[13,15],[23,15],[20,19],[14,19],[15,21],[19,21],[16,25],[12,25]]],
 Turn:[[[6,4],[27,16],[6,28],[11,16]]]
}
function inside(x,y,points){
 let fill=false
 for(let i=0,j=points.length-1;i<points.length;j=i++){
  const [a,b]=points[i],[c,d]=points[j]
  if((b>y)!=(d>y)&&x<(c-a)*(y-b)/(d-b)+a)fill=!fill
 }
 return fill
}
const ink=[24,17,13],shadow=[11,7,5,155]
function sample(name,x,y){
 const r=Math.hypot(x-16,y-16),gold=colors[name]
 if(name==='Mask')return r<15.8?gold:null
 // If the client cannot supply the cave atlas, keep the mouth open
 // and the background transparent instead of drawing a resource disc.
 if(name==='Cave'){
  if(inside(x,y,glyphs.Cave[0]))return gold
  return inside(x,y,[[1,25],[6,13],[13,6],[20,6],[27,14],[31,25]])?ink:null
 }
 if(name==='Turn'){
  if(inside(x,y,glyphs.Turn[0]))return gold
  return inside(x,y,[[1,0],[31,16],[1,32],[7,16]])?ink:null
 }
 if(r>15.8)return null
 if(r>14.8)return shadow
 if(r>13.7)return ink
 if(r>12.25)return gold.map(c=>c*(1.08-y*.012))
 if(name==='Rim')return ink
 if(name==='Crypt'&&((x>=14.6&&x<=17.4&&y>=11&&y<=20)||(y>=13.5&&y<=16&&x>=12&&x<=20)))return ink
 if(glyphs[name].some(p=>inside(x,y,p)))return gold
 return [42-y*.8,33-y*.6,26-y*.4]
}
for(const name of Object.keys(colors)){
 const data=Buffer.alloc(18+64*64*4)
 data[2]=2;data[12]=64;data[14]=64;data[16]=32;data[17]=8
 for(let y=0;y<64;y++)for(let x=0;x<64;x++){
  const offset=18+((63-y)*64+x)*4, sum=[0,0,0]
  let alpha=0
  for(let j=0;j<4;j++)for(let i=0;i<4;i++){
   const c=sample(name,(x+(i+.5)/4)/2,(y+(j+.5)/4)/2)
   if(!c)continue
   const a=c[3]??255
   alpha+=a
   for(let k=0;k<3;k++)sum[k]+=a*c[2-k]
  }
  if(alpha)for(let k=0;k<3;k++)data[offset+k]=Math.min(255,Math.round(sum[k]/alpha))
  data[offset+3]=Math.round(alpha/16)
 }
 fs.writeFileSync(path.join(__dirname,'../ToonKit/Media/Pin'+name+'.tga'),data)
}
