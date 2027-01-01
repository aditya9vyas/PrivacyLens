const source = document.createElement('canvas');
const ctx = source.getContext('2d');
let worker;
async function loadImage(file) {
  if (file) {
    const bitmap = await createImageBitmap(file);
    if (bitmap.width * bitmap.height > 24000000) {
      bitmap.close();
      throw Error('Size');
    }
    source.width = bitmap.width;
    source.height = bitmap.height;
    ctx.drawImage(bitmap,0,0);
    bitmap.close();
  } else {
    source.width=1200; source.height=750;
    ctx.fillStyle='#fff'; ctx.fillRect(0,0,1200,750);
    ctx.fillStyle='#eeeaff'; ctx.fillRect(0,0,1200,144);
    ctx.fillStyle='#392679'; ctx.font='bold 46px Arial';
    ctx.fillText('Account details',70,90);
    ctx.font='36px Arial';
    ['Name','Email','Phone','Payment card','Network IP'].forEach((label,i)=>{
      ctx.fillStyle='#616980'; ctx.fillText(label,70,240+i*105);
      ctx.fillStyle='#182238';
      ctx.fillText(['Alex Morgan','alex@example.com','9876543210','4242 4242 4242 4242','192.168.1.25'][i],440,240+i*105);
    });
  }
  return source.toDataURL().split(',')[1];
}
function chooseImage(sample) {
  if(sample) return loadImage();
  return new Promise((resolve,reject)=>{
    const input=document.createElement('input');
    input.type='file'; input.accept='image/png,image/jpeg,image/webp';
    input.oncancel=()=>resolve('');
    input.onchange=()=>loadImage(input.files[0]).then(resolve,reject);
    input.click();
  });
}
async function scanImage(){
  try {
    worker ??= await Tesseract.createWorker('eng',1,{
      workerPath:'ocr/worker.min.js', corePath:new URL('ocr/tesseract-core-lstm.wasm.js',document.baseURI).href,
      langPath:new URL('ocr',document.baseURI).href, workerBlobURL:false
    });
    await worker.setParameters({tessedit_pageseg_mode:'11'});
    const {data}=await worker.recognize(source,{}, {blocks:true});
    const lines=data.blocks.flatMap(b=>b.paragraphs.flatMap(p=>p.lines.map(l=>
      l.words.map(w=>[w.text,w.bbox.x0,w.bbox.y0,w.bbox.x1,w.bbox.y1]))));
    return JSON.stringify(lines);
  } catch(e) {worker?.terminate(); worker=null; throw e;}
}
function saveImage(json){
  const out=document.createElement('canvas');
  out.width=source.width; out.height=source.height;
  const c=out.getContext('2d');
  c.drawImage(source,0,0);
  for(const [x,y,r,b] of JSON.parse(json))
    c.fillRect(Math.floor(x),Math.floor(y),Math.ceil(r)-Math.floor(x),Math.ceil(b)-Math.floor(y));
  const link=document.createElement('a');
  link.href=out.toDataURL(); link.download='privacy-lens.png'; link.click();
}
function clearImage(){ source.width=0; worker?.terminate(); worker=null; }

function prefersDark(){
  try {
    const saved = localStorage.getItem('PrivacyLens.theme');
    if (saved) return saved === 'dark';
  } catch {}
  return matchMedia('(prefers-color-scheme: dark)').matches;
}
function rememberTheme(dark){
  try { localStorage.setItem('PrivacyLens.theme', dark ? 'dark' : 'light'); } catch {}
}
