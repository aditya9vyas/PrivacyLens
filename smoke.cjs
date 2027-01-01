const {chromium}=require('playwright');
(async()=>{
const browser=await chromium.launch({channel:'chrome'});
try{
const p=await browser.newPage({colorScheme:'light',viewport:{width:1200,height:1000}});
p.on('pageerror',console.error);
p.on('console',m=>console.log(m.text().slice(0,150)));
await p.goto(process.argv[2]||'http://127.0.0.1:8764');
await p.waitForSelector('flt-glass-pane',{state:'attached',timeout:10000}).catch(()=>{});
await p.waitForTimeout(1500);
await p.mouse.click(1132,37);
await p.waitForFunction(()=>localStorage.getItem('PrivacyLens.theme')==='dark');
await p.reload();
await p.waitForSelector('flt-glass-pane',{state:'attached'});
await p.waitForTimeout(1300);
if(process.env.SEMANTICS) await p.locator('flt-semantics-placeholder').evaluate(e=>e.click());
await p.screenshot({path:'/tmp/lens-home.png'});
if (process.env.UPLOAD) {
  const chooser=p.waitForEvent('filechooser');
  await p.mouse.click(600,515);
  const sample=await p.evaluate(()=>{
    const canvas=document.createElement('canvas');
    canvas.width=1200; canvas.height=750;
    const g=canvas.getContext('2d');
    g.fillStyle='white'; g.fillRect(0,0,1200,750);
    g.fillStyle='black'; g.font='36px Arial';
    ['Alex Morgan','alex@example.com','+91 98765 43210','4242 4242 4242 4242','192.168.1.25'].forEach((v,i)=>g.fillText(v,440,240+i*105));
    return canvas.toDataURL().split(',')[1];
  });
  await (await chooser).setFiles({name:'example.png',mimeType:'image/png',buffer:Buffer.from(sample,'base64')});
} else await p.mouse.click(600,570);
if (process.env.SEMANTICS) await p.getByText('Download PNG').waitFor();
else await p.waitForTimeout(process.argv[2]?12000:3500);
await p.screenshot({path:'/tmp/lens-review.png'});
console.log((await p.locator('body').innerText()).slice(-400));
const dl=p.waitForEvent('download',{timeout:15000});
if(process.env.TOOLS){
  async function stroke(x,y,r,b){
    await p.mouse.move(x,y);
    await p.mouse.down();
    await p.mouse.move(r,b,{steps:12});
    await p.mouse.up();
  }
  await p.mouse.click(598,232); // Solid oval
  await stroke(700,405,800,455);
  await p.mouse.click(690,232); // Solid brush
  await stroke(700,535,820,535);
  await p.mouse.click(370,232); // Blur brush on the title
  await stroke(258,407,485,407);
  await p.mouse.click(598,232); // Blur oval on name
  await stroke(470,470,660,537);
  await p.mouse.click(490,232); // Blur rectangle over Email label
  await stroke(240,545,360,595);
  await p.screenshot({path:'/tmp/tools.png'});
  await p.mouse.click(650,952);
} else {
await p.mouse.move(477,405);
await p.mouse.down();
await p.mouse.move(645,455,{steps:10});
await p.mouse.up();
await p.mouse.click(660,880);
}
const bytes=require('fs').readFileSync(await (await dl).path());
if(process.env.TOOLS) require('fs').writeFileSync('/tmp/tools-out.png',bytes);
const pixels=await p.evaluate(async b=>{
const img=new Image();img.src='data:image/png;base64,'+b;await img.decode();
const c=document.createElement('canvas');c.width=img.width;c.height=img.height;
const g=c.getContext('2d');g.drawImage(img,0,0);
return [230,335,440,545,650].map(y=>[...g.getImageData(450,y,1,1).data])
},bytes.toString('base64'));
require('node:assert/strict').deepEqual(pixels.slice(process.env.TOOLS?1:0),Array(process.env.TOOLS?4:5).fill([0,0,0,255]));
await p.mouse.click(1132,37);
await p.waitForFunction(()=>localStorage.getItem('PrivacyLens.theme')==='light');
console.log('Exported mask checks passed');
}finally{await browser.close()}
})();
