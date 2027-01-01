const {chromium}=require('playwright');
(async()=>{
const b=await chromium.launch({channel:'chrome'});
try{
const p=await b.newPage();
await p.goto(process.argv[2]||'http://127.0.0.1:8764/');
console.log(await p.evaluate(async()=>{
const results=[];
for(const [size,dark,text] of [[16,false,'Mobile: +91 98765 43210'],[11,true,'Email: alex@example.com'],[12,false,'Phone: 98765 43210'],[14,true,'PAN: ABCDE 1234 F'],[16,false,'Email: contact@example.org'],[10,false,'9876543210']]){
source.width=420; source.height=230;
ctx.fillStyle=dark?'#141424':'white';ctx.fillRect(0,0,420,230);
ctx.fillStyle=dark?'#fff':'#222';ctx.font=size+'px Arial';ctx.fillText(text,23,90);
results.push([text,JSON.parse(await scanImage()).map(l=>l.map(w=>w[0]).join(' ')).join('|')])
}return results;
}));
}finally{await b.close()}
})();
