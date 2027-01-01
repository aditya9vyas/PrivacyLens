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
async function scanImage(retry=false){
  try {
    worker ??= await Tesseract.createWorker('eng',1,{
      workerPath:'ocr/worker.min.js', corePath:new URL('ocr/tesseract-core-lstm.wasm.js',document.baseURI).href,
      langPath:new URL('ocr',document.baseURI).href, workerBlobURL:false
    });
    // Keep the original canvas untouched for export. Limit temporary OCR memory.
    const scale = Math.max(1,Math.min(3,Math.sqrt(4000000/(source.width*source.height))));
    const input=document.createElement('canvas');
    input.width=Math.round(source.width*scale);
    input.height=Math.round(source.height*scale);
    const g=input.getContext('2d');
    g.fillStyle='white';
    g.fillRect(0,0,input.width,input.height);
    g.filter=retry?'grayscale(1) contrast(160%)':'none';
    g.drawImage(source,0,0,input.width,input.height);
    await worker.setParameters({tessedit_pageseg_mode:retry?'6':'11'});
    const {data}=await worker.recognize(input,{}, {blocks:true});
    const lines=(data.blocks||[]).flatMap(b=>b.paragraphs.flatMap(p=>p.lines.map(l=>
      l.words.map(w=>[w.text,w.bbox.x0/scale,w.bbox.y0/scale,w.bbox.x1/scale,w.bbox.y1/scale])))).filter(l=>l.length);
    input.width=0;
    return JSON.stringify(lines);
  } catch(e) {worker?.terminate(); worker=null; throw e;}
}
function saveImage(bytes){
  const url=URL.createObjectURL(new Blob([bytes],{type:'image/png'}));
  const link=document.createElement('a');
  link.href=url;
  link.download='privacy-lens.png';
  link.click();
  setTimeout(()=>URL.revokeObjectURL(url),60000);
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
