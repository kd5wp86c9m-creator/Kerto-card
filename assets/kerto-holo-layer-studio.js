/* KERTO CARD — Decorative Holographic Logo Layer Studio */
(() => {
  'use strict';
  const $ = id => document.getElementById(id);
  const studio = document.getElementById('studioScreen');
  if (!studio || document.getElementById('kertoHoloLayerStudio')) return;
  const panel = document.querySelector('#studioScreen .panel.right');
  if (!panel) return;
  const box = document.createElement('section');
  box.id = 'kertoHoloLayerStudio';
  box.className = 'toolbox';
  box.innerHTML = '<h3 style="margin-top:0">KERTO · Holografická grafická vrstva</h3>' +
    '<p class="small">Dekoratívne logo ako samostatná priehľadná vrstva pre vlastné klubové a členské návrhy.</p>' +
    '<div class="field"><label for="khOpacity">Priehľadnosť grafiky</label><input id="khOpacity" type="range" min="5" max="100" value="42"><span class="small" id="khOpacityVal">42 %</span></div>' +
    '<div class="field"><label for="khDots">Jemné poltónové bodky</label><input id="khDots" type="range" min="0" max="100" value="38"><span class="small" id="khDotsVal">38 %</span></div>' +
    '<div class="field"><label for="khStyle">Farebný štýl</label><select id="khStyle"><option value="prism">Dúhový hranol</option><option value="gold">Jemné zlato</option><option value="silver">Strieborný chróm</option><option value="ice">Ľadový opál</option></select></div>' +
    '<div class="field"><label for="khScale">Veľkosť loga na karte</label><input id="khScale" type="range" min="35" max="100" value="76"><span class="small" id="khScaleVal">76 %</span></div>' +
    '<label class="toggleline"><input id="khWaves" type="checkbox" checked> Jemné dekoratívne vlny</label>' +
    '<div class="row"><button type="button" id="khPreview">Obnoviť náhľad</button><button type="button" class="primary" id="khAdd">Pridať vrstvu na kartu</button></div>' +
    '<div class="row"><button type="button" id="khExport">Exportovať priehľadné PNG</button><button type="button" id="khMask">Exportovať masku PNG</button></div>' +
    '<p class="small" id="khStatus" role="status">Výstup: 1006 × 640 px. Priehľadné miesta PNG nechávajú podklad presvitať; tlačiareň však netlačí priehľadný atrament.</p>' +
    '<canvas id="khCanvas" width="1006" height="640" style="display:none"></canvas>';
  panel.insertBefore(box, panel.querySelector('.toolbox.premium-effects') || panel.firstChild);
  const canvas = $('khCanvas'), ctx = canvas.getContext('2d');
  let lastArtwork = null, lastMask = null;
  const palettes = {
    prism:['#75f5ff','#8a8cff','#e7a5ff','#ffe49a','#8effd0'],
    gold:['#fff0b0','#e5bd65','#a87525','#fff4cb','#c18b34'],
    silver:['#ffffff','#b8d8e9','#778ca7','#f7fbff','#9cadd0'],
    ice:['#f3ffff','#a8f0ff','#b8baff','#f5caff','#b4ffe7']
  };
  function drawArtwork(){
    const W=canvas.width,H=canvas.height,cx=W/2,cy=H/2;
    ctx.clearRect(0,0,W,H);
    const alpha=+$('khOpacity').value/100,dot=+$('khDots').value/100,scale=+$('khScale').value/100;
    const palette=palettes[$('khStyle').value]||palettes.prism;
    const logoW=760*scale,logoH=300*scale;
    ctx.save();ctx.globalAlpha=alpha;
    if($('khWaves').checked){
      for(let band=0;band<5;band++){
        ctx.beginPath();
        for(let x=0;x<=W;x+=5){
          const y=cy+Math.sin(x/72+band*.68)*(48+band*7)+Math.sin(x/29+band)*10;
          if(x===0)ctx.moveTo(x,y);else ctx.lineTo(x,y);
        }
        const g=ctx.createLinearGradient(0,cy-100,W,cy+100);
        palette.forEach((col,i)=>g.addColorStop(i/(palette.length-1),col));
        ctx.strokeStyle=g;ctx.lineWidth=1.6;ctx.globalAlpha=alpha*.5;ctx.stroke();
      }
    }
    const sw=logoW*.31,sh=logoH*.56,sx=cx-sw/2,sy=cy-logoH*.46;
    const grad=ctx.createLinearGradient(sx,sy,sx+sw,sy+sh);
    palette.forEach((col,i)=>grad.addColorStop(i/(palette.length-1),col));
    ctx.globalAlpha=alpha*.92;ctx.strokeStyle=grad;ctx.lineWidth=5*scale;
    ctx.beginPath();ctx.moveTo(sx+sw*.12,sy);ctx.lineTo(sx+sw*.88,sy);
    ctx.lineTo(sx+sw*.82,sy+sh*.58);ctx.quadraticCurveTo(cx,sy+sh*1.04,sx+sw*.18,sy+sh*.58);ctx.closePath();ctx.stroke();
    ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillStyle=grad;
    ctx.font='700 '+Math.round(150*scale)+'px Georgia,serif';ctx.fillText('K',cx,sy+sh*.43);
    ctx.font='800 '+Math.round(66*scale)+'px Arial,sans-serif';ctx.fillText('KERTO CARD',cx,cy+logoH*.31);
    ctx.globalAlpha=alpha*.75;ctx.lineWidth=2.5*scale;
    ctx.beginPath();ctx.moveTo(cx-logoW*.48,cy+logoH*.48);ctx.lineTo(cx+logoW*.48,cy+logoH*.48);ctx.strokeStyle=grad;ctx.stroke();
    ctx.font=Math.round(31*scale)+'px Arial,sans-serif';ctx.fillText('✦  ✦  ✦',cx,cy+logoH*.66);
    ctx.restore();
    if(dot>0){
      const mask=document.createElement('canvas');mask.width=W;mask.height=H;
      const m=mask.getContext('2d');m.drawImage(canvas,0,0);m.globalCompositeOperation='destination-in';
      const spacing=10,radius=1.1+dot*1.8;
      for(let y=0;y<H;y+=spacing)for(let x=0;x<W;x+=spacing){
        const wave=(Math.sin(x/53)+Math.cos(y/47)+2)/4;
        m.fillStyle='rgba(255,255,255,'+(.24+wave*.66)+')';
        m.beginPath();m.arc(x,y,radius,0,Math.PI*2);m.fill();
      }
      ctx.clearRect(0,0,W,H);ctx.drawImage(mask,0,0);
    }
    lastArtwork=canvas.toDataURL('image/png');
    $('khStatus').textContent='Hotovo: priehľadné PNG 1006 × 640 px · grafika '+Math.round(alpha*100)+' % · poltón '+Math.round(dot*100)+' %.';
    return lastArtwork;
  }
  function makeMask(dataUrl){
    return new Promise(resolve=>{
      const img=new Image();
      img.onload=()=>{
        const c=document.createElement('canvas');c.width=canvas.width;c.height=canvas.height;
        const x=c.getContext('2d');x.drawImage(img,0,0);
        const im=x.getImageData(0,0,c.width,c.height),d=im.data;
        for(let i=0;i<d.length;i+=4){
          const a=d[i+3]/255,lum=(d[i]*.2126+d[i+1]*.7152+d[i+2]*.0722)/255;
          const v=Math.round(255*a*(.35+lum*.65));
          d[i]=d[i+1]=d[i+2]=v;d[i+3]=255;
        }
        x.putImageData(im,0,0);resolve(c.toDataURL('image/png'));
      };
      img.onerror=()=>resolve(null);img.src=dataUrl;
    });
  }
  function download(data,name){
    if(!data){$('khStatus').textContent='Najskôr obnov náhľad.';return}
    const a=document.createElement('a');a.href=data;a.download=name;document.body.appendChild(a);a.click();a.remove();
  }
  ['khOpacity','khDots','khScale'].forEach(id=>$(id).addEventListener('input',()=>{
    const labels={khOpacity:'khOpacityVal',khDots:'khDotsVal',khScale:'khScaleVal'};
    $(labels[id]).textContent=$(id).value+' %';drawArtwork();
  }));
  $('khStyle').addEventListener('change',drawArtwork);$('khWaves').addEventListener('change',drawArtwork);
  $('khPreview').addEventListener('click',drawArtwork);
  $('khExport').addEventListener('click',()=>download(lastArtwork||drawArtwork(),'KERTO_CARD_decorative_holo_layer.png'));
  $('khMask').addEventListener('click',async()=>{
    if(!lastArtwork)drawArtwork();lastMask=await makeMask(lastArtwork);
    download(lastMask,'KERTO_CARD_grayscale_artwork_mask.png');
  });
  $('khAdd').addEventListener('click',()=>{
    const src=lastArtwork||drawArtwork(),o=make('image');
    o.src=src;o.text='KERTO CARD – dekoratívna holografická vrstva';
    o.x=12;o.y=20;o.w=76;o.h=60;o.opacity=100;
    active().push(o);render();select(o.id);toast('Dekoratívna vrstva KERTO CARD pridaná');
  });
  drawArtwork();
})();