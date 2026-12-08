/* KERTO CARD — PHOTO ONLY: transparent grayscale photo overlay */
(() => {
  'use strict';
  const $ = id => document.getElementById(id);
  const studio = document.getElementById('studioScreen');
  const panel = document.querySelector('#studioScreen .panel.right');
  if (!studio || !panel || document.getElementById('kertoPhotoOnlyStudio')) return;
  const box = document.createElement('section');
  box.id = 'kertoPhotoOnlyStudio';
  box.className = 'toolbox';
  box.innerHTML =
    '<h3 style="margin-top:0">KERTO · PHOTO ONLY</h3>' +
    '<p class="small">Pripraví iba čiernobielu fotografiu na priehľadnom plátne veľkosti karty. Ostatné pixely zostanú priehľadné – nevkladá meno, čiarový kód ani pozadie.</p>' +
    '<div class="field"><label for="kpFile">Vybrať fotografiu</label><input id="kpFile" type="file" accept="image/*"></div>' +
    '<div class="field"><label for="kpX">Vodorovná pozícia (%)</label><input id="kpX" type="range" min="0" max="90" value="8"><span class="small" id="kpXVal">8 %</span></div>' +
    '<div class="field"><label for="kpY">Zvislá pozícia (%)</label><input id="kpY" type="range" min="0" max="90" value="12"><span class="small" id="kpYVal">12 %</span></div>' +
    '<div class="field"><label for="kpW">Šírka fotografie (%)</label><input id="kpW" type="range" min="5" max="55" value="22"><span class="small" id="kpWVal">22 %</span></div>' +
    '<div class="field"><label for="kpH">Výška fotografie (%)</label><input id="kpH" type="range" min="8" max="75" value="32"><span class="small" id="kpHVal">32 %</span></div>' +
    '<label class="toggleline"><input id="kpInvert" type="checkbox"> Inverzné čiernobiele (negatív)</label>' +
    '<div class="row"><button type="button" id="kpAdd" class="primary">Pridať PHOTO ONLY vrstvu</button><button type="button" id="kpExport">Exportovať priehľadné PNG</button></div>' +
    '<p class="small" id="kpStatus" role="status">Najprv vyber fotografiu. Náhľad a výstup majú 1006 × 640 px pri 300 dpi cieľovej karty.</p>' +
    '<canvas id="kpCanvas" width="1006" height="640" style="width:100%;max-width:360px;height:auto;background: repeating-conic-gradient(#ddd 0 25%,#fff 0 50%) 0/16px 16px;border:1px solid #888"></canvas>';
  panel.insertBefore(box, panel.firstChild);
  const canvas=$('kpCanvas'), ctx=canvas.getContext('2d',{willReadFrequently:true});
  let photo=null, output=null;
  function renderPhoto(){
    ctx.clearRect(0,0,canvas.width,canvas.height);
    if(!photo){output=null;return}
    const x=+$('kpX').value/100*canvas.width, y=+$('kpY').value/100*canvas.height;
    const w=+$('kpW').value/100*canvas.width, h=+$('kpH').value/100*canvas.height;
    const scale=Math.max(w/photo.width,h/photo.height), sw=photo.width*scale, sh=photo.height*scale;
    const temp=document.createElement('canvas');temp.width=Math.max(1,Math.round(w));temp.height=Math.max(1,Math.round(h));
    const t=temp.getContext('2d',{willReadFrequently:true});
    const ox=(temp.width-sw)/2, oy=(temp.height-sh)/2;
    t.drawImage(photo,ox,oy,sw,sh);
    const pixels=t.getImageData(0,0,temp.width,temp.height), d=pixels.data;
    for(let i=0;i<d.length;i+=4){
      const lum=Math.round(.2126*d[i]+.7152*d[i+1]+.0722*d[i+2]);
      const v=$('kpInvert').checked?255-lum:lum;
      d[i]=d[i+1]=d[i+2]=v;
    }
    t.putImageData(pixels,0,0);
    ctx.drawImage(temp,x,y,temp.width,temp.height);
    output=canvas.toDataURL('image/png');
    $('kpStatus').textContent='Pripravené: iba fotografia, priehľadné okolie, 1006 × 640 px. Poloha '+Math.round(x/canvas.width*100)+' % / '+Math.round(y/canvas.height*100)+' %.';
  }
  $('kpFile').addEventListener('change',e=>{
    const file=e.target.files&&e.target.files[0];if(!file)return;
    const url=URL.createObjectURL(file), img=new Image();
    img.onload=()=>{photo=img;renderPhoto();URL.revokeObjectURL(url)};
    img.onerror=()=>{$('kpStatus').textContent='Fotografiu sa nepodarilo načítať.';URL.revokeObjectURL(url)};
    img.src=url;
  });
  ['kpX','kpY','kpW','kpH'].forEach(id=>$(id).addEventListener('input',()=>{
    $(id+'Val').textContent=$ (id).value+' %';renderPhoto();
  }));
  $('kpInvert').addEventListener('change',renderPhoto);
  $('kpExport').addEventListener('click',()=>{
    if(!output){$('kpStatus').textContent='Najskôr vyber fotografiu.';return}
    const a=document.createElement('a');a.href=output;a.download='KERTO_PHOTO_ONLY_transparent_1006x640.png';document.body.appendChild(a);a.click();a.remove();
  });
  $('kpAdd').addEventListener('click',()=>{
    if(!output){$('kpStatus').textContent='Najskôr vyber fotografiu.';return}
    const layer=make('image');layer.src=output;layer.text='PHOTO ONLY – čiernobiela fotografia';
    layer.x=0;layer.y=0;layer.w=100;layer.h=100;layer.opacity=100;
    active().push(layer);render();select(layer.id);
    toast('PHOTO ONLY vrstva pridaná – skontroluj zarovnanie');
  });
})();