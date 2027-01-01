const {chromium}=require('playwright');
(async()=>{
const browser=await chromium.launch({channel:'chrome'});
try{
const p=await browser.newPage({viewport:{width:1200,height:1000}});
p.on('pageerror',console.error);
p.on('console',m=>console.log(m.text().slice(0,150)));
await p.goto('http://127.0.0.1:8764');
await p.waitForSelector('flt-glass-pane',{state:'attached',timeout:10000}).catch(()=>{});
await p.waitForTimeout(1500);
await p.screenshot({path:'/tmp/lens-home.png'});
await p.mouse.click(600,570);
await p.waitForTimeout(3500);
await p.screenshot({path:'/tmp/lens-review.png'});
console.log((await p.locator('body').innerText()).slice(-400));
await p.mouse.move(477,378);
await p.mouse.down();
await p.mouse.move(645,424,{steps:10});
await p.mouse.up();
const dl=p.waitForEvent('download',{timeout:6000});
await p.mouse.click(660,891);
const bytes=require('fs').readFileSync(await (await dl).path());
const pixels=await p.evaluate(async b=>{
const img=new Image();img.src='data:image/png;base64,'+b;await img.decode();
const c=document.createElement('canvas');c.width=img.width;c.height=img.height;
const g=c.getContext('2d');g.drawImage(img,0,0);
return [230,335,440,545,650].map(y=>[...g.getImageData(450,y,1,1).data])
},bytes.toString('base64'));
require('node:assert/strict').deepEqual(pixels,Array(5).fill([0,0,0,255]));
console.log('All five mask samples passed');
}finally{await browser.close()}
})();
