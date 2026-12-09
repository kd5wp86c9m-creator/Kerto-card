/* KERTO CARD — Zebra ribbon knowledge base and visual panel simulator.
   Visual effects are estimates only; final panel routing and density are controlled by the Zebra driver. */
(()=>{
'use strict';
const $=id=>document.getElementById(id);
const catalog={
 YMCKO:{name:'YMCKO · 5 panelov',panels:[['Y','Žltá','Farebná zložka obrazu.'],['M','Purpurová','Farebná zložka obrazu.'],['C','Azúrová','Farebná zložka obrazu.'],['K','Čierna živica','Ostrý čierny text, QR a čiarové kódy; 1-bitová maska.'],['O','Ochranný overlay','Priehľadná ochrana proti UV vyblednutiu a oderu.']]},
 YMCKOK:{name:'YMCKOK · 6 panelov',panels:[['Y','Žltá','Farebná zložka.'],['M','Purpurová','Farebná zložka.'],['C','Azúrová','Farebná zložka.'],['K','Čierna – predná','Ostrý text, linky a kódy na prednej strane.'],['O','Ochranný overlay','Ochranná vrstva podľa nastavenia ovládača.'],['K₂','Čierna – druhá','Druhý čierny panel určený na zadnú stranu pri podporovanej kombinácii.']]},
 '½YMCKO':{name:'½ YMCKO · polovičné farebné panely',panels:[['½Y','Polovičná žltá','Farebná tlač len vo vyhradenej časti šírky.'],['½M','Polovičná purpurová','Farebná tlač len vo vyhradenej časti šírky.'],['½C','Polovičná azúrová','Farebná tlač len vo vyhradenej časti šírky.'],['K','Čierna','Čierny text, kódy a detaily v plnej šírke.'],['O','Overlay','Ochrana tlače v plnej šírke.']]},
 YMCPKO:{name:'YMCPKO · perleťový panel',panels:[['Y','Žltá','Farebná zložka.'],['M','Purpurová','Farebná zložka.'],['C','Azúrová','Farebná zložka.'],['P','Perleťová','Farebne meniaci sa perleťový bezpečnostný prvok; vhodný na logo, znak alebo ornament.'],['K','Čierna','Ostré čierne detaily; neprekrývať bez rozmyslu s P maskou.'],['O','Overlay','Ochranná vrstva podľa konfigurácie.']]},
 SrDYMCKO:{name:'SrDYMCKO · strieborný efekt',panels:[['Sr','Strieborná živica','Metalický základ alebo bitmapový motív; možno podtlačiť farebnými YMC vrstvami.'],['D','Čierna farbivová','Plynulé sivé tóny a fotografické prechody.'],['Y','Žltá','Farebná zložka.'],['M','Purpurová','Farebná zložka.'],['C','Azúrová','Farebná zložka.'],['K','Čierna živica','Text a ostré detaily.'],['O','Overlay','Ochrana povrchu.']]},
 YMCKLL:{name:'YMCKLL · dve ochranné L vrstvy',panels:[['Y','Žltá','Farebná zložka.'],['M','Purpurová','Farebná zložka.'],['C','Azúrová','Farebná zložka.'],['K','Čierna','Ostrý text a kódy.'],['L₁','L ochranná / bezpečnostná','Hrubšia ochranná vrstva; bitmapa môže vytvoriť watermark a UV fluoreskujúci prvok.'],['L₂','Druhá L vrstva','Dodatočná ochrana; pri správnom nastavení môže jedna L vrstva niesť bezpečnostný bitmapový motív.']]},
 KrO:{name:'KrO · čierna živica + overlay',panels:[['Kr','Čierna živica','Ostrý čierny text a kódy.'],['O','Overlay','Ochrana čiernych prvkov proti oderu.']]},
 KdO:{name:'KdO · čierna farbivová + overlay',panels:[['Kd','Čierna farbivová','Plynulé odtiene sivej; vhodnejšia na monochromatické fotografie.'],['O','Overlay','Ochranná vrstva.']]},
 MonoK:{name:'Monochromatická čierna',panels:[['K','Čierna','Jednofarebná živicová tlač; ostrý text, linky a kódy, nie plnofarebná fotografia.']]},
 MonoGold:{name:'Monochromatická metalická zlatá',panels:[['G','Metalická zlatá','Jednofarebné zlaté nápisy, logá a ozdobné prvky; nejde o farebný zlatý gradient.']]},
 MonoSilver:{name:'Monochromatická metalická strieborná',panels:[['S','Metalická strieborná','Jednofarebné strieborné nápisy a logá.']]},
 MonoWhite:{name:'Monochromatická biela',panels:[['W','Biela','Biele prvky na tmavých kartách, ak je použitá kompatibilná biela páska.']]}
};
const descriptions={
 Y:'Žltá zložka farebného obrazu. Spolu s M a C vytvára plnofarebnú fotografiu a grafiku.',
 M:'Purpurová zložka farebného obrazu. Spolu s Y a C mieša farebné odtiene.',
 C:'Azúrová zložka farebného obrazu. Spolu s Y a M vytvára široký rozsah farieb.',
 K:'Živicová čierna. Používaj ju na ostrý text, jemné linky, QR a čiarové kódy. Pripravuj kontrastnú 1-bitovú masku.',
 'K₂':'Druhý čierny panel. Pri YMCKOK sa používa pre druhú stranu podľa kombinácie nastavenej v ovládači.',
 O:'Priehľadný ochranný overlay. Chráni farbivové vrstvy pred UV žiarením a oderom; nie je to holografická fólia.',
 P:'Perleťový panel mení vzhľad podľa uhla svetla. Vhodný na skryté logo, znak, ornament alebo bezpečnostný motív.',
 Sr:'Strieborná živicová vrstva. Vytvorí metalický podklad; pri správnom poradí sa dá podtlačiť farebnou grafikou.',
 'L₁':'Špeciálna hrubšia ochranná L vrstva. Môže niesť bitmapový bezpečnostný motív, ktorý sa javí ako watermark a môže fluoreskovať pod UV svetlom.',
 'L₂':'Druhá L vrstva pridáva ochranu. Kombinácia L vrstiev zvyšuje odolnosť proti oderu oproti bežnému O panelu.',
 Kd:'Čierna farbivová vrstva vytvára plynulé sivé tóny a je vhodnejšia pre monochromatické fotografie než živicová K.',
 Kr:'Čierna živicová tlač pre text a kódy; O panel ju môže chrániť proti oderu.',
 G:'Monochromatická metalická zlatá páska vytlačí plné zlaté prvky; nevytvára plnofarebný metalický gradient.',
 S:'Monochromatická strieborná páska tlačí jednofarebné strieborné prvky.',
 W:'Biela monochromatická páska sa hodí na kontrastné biele prvky na tmavom PVC.'
};
let current='YMCKO',activePanel='K',bitmap=null,bitmapName='',previewSide='front',enabledPanels=new Set();
const panelVisual={Y:'#e9ce36',M:'#db4b9a',C:'#38b9d0',K:'#151515','K₂':'#292929',O:'#d8d8d8',P:'#d8b8ec',Sr:'#c5c8ce',D:'#777','L₁':'#b7c8d4','L₂':'#dce5eb',Kd:'#555',Kr:'#111',G:'#d6ad45',S:'#c4c8ce',W:'#fff','½Y':'#e9ce36','½M':'#db4b9a','½C':'#38b9d0'};
function renderPanels(){
 const def=catalog[current],strip=$('rsRibbonStrip'),list=$('rsPanelList');
 if(!strip||!list)return;
 $('rsRibbonName').textContent=def.name;
 strip.innerHTML=def.panels.map(p=>'<div class="rs-panel '+(p[0]===activePanel?'active':'')+'" data-panel="'+p[0]+'"><strong>'+p[0]+'</strong><small>'+p[1]+'</small><button type="button" data-rs-select="'+p[0]+'">Vybrať</button></div>').join('');
 list.innerHTML=def.panels.map(p=>'<div class="rs-panel-row"><input type="checkbox" '+(enabledPanels.has(p[0])?'checked':'')+' data-rs-enabled="'+p[0]+'"><div><b>'+p[0]+' · '+p[1]+'</b><small>'+p[2]+'</small></div><button type="button" data-rs-select="'+p[0]+'">Nastaviť</button></div>').join('');
 $('rsPanelHelp').textContent=(descriptions[activePanel]||def.panels.find(p=>p[0]===activePanel)?.[2]||'Vyber panel pre vysvetlenie.')+' Náhľad je iba orientačná simulácia.';
 $('rsRibbonCaution').textContent=current==='YMCPKO'?'Pozor: pri perleťovej tlači treba v Zebra ovládači zapnúť Pearlescent panel a vybrať správny bitmapový režim.':current==='SrDYMCKO'?'Pozor: strieborný panel vyžaduje samostatný obrazový podklad alebo bitmapu podľa režimu ovládača.':current==='YMCKLL'?'Pozor: L bitmapa a ochranný overlay sa nastavujú v Zebra ovládači; fyzický UV efekt si over UV lampou na skúšobnej karte.':'Zvolený typ pásky je katalógový profil. Over rovnaké označenie v Zebra ovládači pred tlačou.';
 drawPreview();
}
function drawPreview(){
 const canvas=$('rsPreviewCanvas'),img=$('psPreview'+(previewSide==='front'?'Front':'Back'));
 if(!canvas)return;
 const w=1006,h=635;canvas.width=w;canvas.height=h;
 const c=canvas.getContext('2d');c.fillStyle='#17120a';c.fillRect(0,0,w,h);
 if(img&&img.src&&img.complete&&img.naturalWidth){c.drawImage(img,0,0,w,h)}else{c.fillStyle='#d8ad45';c.font='bold 36px system-ui';c.fillText('KERTO CARD',45,90);c.fillStyle='#cbb98e';c.font='18px system-ui';c.fillText('Náhľad vrstiev – najprv prenes návrh z grafického štúdia',45,130)}
 const p=catalog[current].panels.find(x=>x[0]===activePanel);
 if(p&&enabledPanels.has(activePanel)){
  c.save();c.globalAlpha=.28;
  if(activePanel==='P'){const g=c.createLinearGradient(0,0,w,h);['#e8b7ed','#fff0a0','#9de8e2','#a8b8ff','#f4c4dd'].forEach((v,i)=>g.addColorStop(i/4,v));c.fillStyle=g;c.fillRect(0,0,w,h);c.globalCompositeOperation='screen';for(let x=0;x<w;x+=14){c.fillStyle='#fff';c.fillRect(x,0,2,h)}}
  else if(activePanel==='Sr'){const g=c.createLinearGradient(0,0,w,h);g.addColorStop(0,'#525966');g.addColorStop(.5,'#f5f6f8');g.addColorStop(1,'#6f7884');c.fillStyle=g;c.fillRect(0,0,w,h)}
  else if(activePanel==='O'||activePanel==='L₁'||activePanel==='L₂'){c.fillStyle='#fff';c.fillRect(0,0,w,h);c.globalAlpha=.5;c.strokeStyle='#fff';c.lineWidth=2;for(let x=0;x<w;x+=12){c.beginPath();c.moveTo(x,0);c.lineTo(x+120,h);c.stroke()}}
  else if(activePanel==='K'||activePanel==='K₂'||activePanel==='Kr'){c.globalAlpha=.65;c.fillStyle='#000';c.fillRect(0,0,w,h);c.globalCompositeOperation='destination-out';if(bitmap){c.drawImage(bitmap,0,0,w,h)}else{c.font='bold 48px monospace';c.fillStyle='#000';c.globalCompositeOperation='source-over';c.fillText('K / 1-BIT MASK',40,h-55)}}
  else{c.fillStyle=panelVisual[activePanel]||'#888';c.fillRect(0,0,w,h)}
  c.restore();
 }
 c.fillStyle='#fff';c.font='bold 18px system-ui';c.fillText('SIMULÁCIA: '+activePanel+' · '+current,20,h-18);
}
function showRibbon(){
 const val=$('rsRibbonSelect')?.value||'YMCKO';current=val;
 activePanel=catalog[current].panels[0][0];enabledPanels=new Set(catalog[current].panels.map(p=>p[0]));renderPanels();
}
function exportMask(){
 const source=$('rsPreviewCanvas');if(!source)return;
 const out=document.createElement('canvas');out.width=source.width;out.height=source.height;
 const ctx=out.getContext('2d'),data=source.getContext('2d').getImageData(0,0,source.width,source.height),im=ctx.createImageData(out.width,out.height);
 for(let i=0;i<data.data.length;i+=4){const y=.299*data.data[i]+.587*data.data[i+1]+.114*data.data[i+2],v=y>128?255:0;im.data[i]=im.data[i+1]=im.data[i+2]=v;im.data[i+3]=255}
 ctx.putImageData(im,0,0);
 const a=document.createElement('a');a.href=out.toDataURL('image/png');a.download='KERTO-'+current+'-'+activePanel.replace('₂','2').replace('₁','1')+'-MASK.png';a.click();
}

function bridge(){
 const b=window.kertoZebraBridge;
 return b&&typeof b.getStatus==='function'?b:null;
}
function renderControlStatus(){
 const el=$('rsControlStatus');if(!el)return;
 const b=bridge();
 el.innerHTML=b
 ?'<span class="rs-tag">Bridge dostupný</span><p class="rs-muted">Natívny most KERTO ↔ Zebra je prítomný. Stav zariadenia načítaj cez tlačidlo Overiť tlačiareň.</p>'
 :'<span class="rs-tag">Režim návrhu</span><p class="rs-muted">Zatiaľ bez natívneho KERTO Print Bridge. Webová aplikácia nevie sama nainštalovať ani nahradiť podpísaný Zebra ovládač.</p>';
}
async function checkPrinter(){
 const b=bridge(),out=$('rsDeviceResult');
 if(!out)return;
 if(!b){out.textContent='Tlačiareň sa z webovej stránky nedá priamo overiť. Nainštaluj oficiálny Zebra ZC100/300 ovládač a následne natívny KERTO Print Bridge.';return}
 out.textContent='Overujem stav tlačiarne…';
 try{const v=await b.getStatus();if(v?.ribbonProfile&&catalog[v.ribbonProfile]){current=v.ribbonProfile;$('rsRibbonSelect').value=current;$('rsManualRibbonName').textContent=current;enabledPanels=new Set(catalog[current].panels.map(p=>p[0]));renderPanels()}out.textContent=JSON.stringify(v,null,2)}catch(e){out.textContent='Automatická identifikácia zlyhala. Môžeš zvoliť ručný profil, ak je fyzická páska kompatibilná. Detail: '+(e?.message||String(e))}
}
async function applyProfile(){
 const b=bridge(),out=$('rsDeviceResult'),manual=$('rsManualRibbon')?.checked;
 if(!manual){out.textContent='Vyber ručný profil, ak automatická identifikácia pásky zlyhala.';return}
 if(!b){out.textContent='Profil '+current+' je vybraný iba v KERTO. Na skutočné nastavenie ovládača je potrebný natívny KERTO Print Bridge. Fyzickú autentifikáciu pásky nemožno obísť.';return}
 out.textContent='Posielam profil do ovládača…';
 try{
  const result=await b.configurePrint({printer:'Zebra ZC300',ribbonProfile:current,manualRibbonOverride:true,panels:Array.from(enabledPanels),side:previewSide,mode:'driver-profile'});
  out.textContent=JSON.stringify(result,null,2);
 }catch(e){out.textContent='Ovládač odmietol konfiguráciu: '+(e?.message||String(e))}
}
async function sendPrintJob(){
 const b=bridge(),out=$('rsDeviceResult');
 if(!b){out.textContent='Tlač nebola odoslaná. Chýba natívny KERTO Print Bridge a oficiálny Zebra ovládač.';return}
 if(!$('rsManualRibbon')?.checked){out.textContent='Najprv potvrď ručný profil pásky alebo použi automaticky zistený profil.';return}
 try{
  const result=await b.print({printer:'Zebra ZC300',ribbonProfile:current,panels:Array.from(enabledPanels),front:$('psPreviewFront')?.src||null,back:$('psPreviewBack')?.src||null,duplex:$('printStudioSides')?.value==='both'});
  out.textContent=JSON.stringify(result,null,2);
 }catch(e){out.textContent='Tlačová úloha zlyhala: '+(e?.message||String(e))}
}
function init(){
 if(!$('printStudioScreen')||$('ribbonStudio'))return;
 const host=$('printStudioScreen').querySelector('.projects-panel');if(!host)return;
 const section=document.createElement('section');section.id='ribbonStudio';section.className='ribbon-studio';
 section.innerHTML='<div class="rs-head"><div><div class="rs-kicker">KERTO MATERIAL INTELLIGENCE</div><h2>Ribbon & Panel Studio</h2><p class="rs-muted">Panelový sprievodca pre Zebra ZC300 · výber pásky, vysvetlenia, bitmapové masky a približná vizualizácia.</p></div><span class="rs-tag">CR80 · 300 DPI</span></div><div class="rs-grid"><div class="rs-box"><div class="field"><label for="rsRibbonSelect">Typ nainštalovanej pásky</label><select id="rsRibbonSelect">'+Object.entries(catalog).map(([k,v])=>'<option value="'+k+'">'+v.name+'</option>').join('')+'</select></div><div class="rs-muted" id="rsRibbonName"></div><div class="rs-panels" id="rsRibbonStrip"></div><div class="rs-panel-help" id="rsPanelHelp"></div><div class="rs-note" id="rsRibbonCaution"></div><div class="rs-tools"><button type="button" id="rsExportMask" class="primary">Exportovať masku panelu PNG</button><label class="filebtn" for="rsBitmapFile">Načítať bitmapu / logo</label><input id="rsBitmapFile" type="file" accept="image/png,image/jpeg,image/bmp" hidden></div><p class="rs-muted">Maska PNG je pracovný podklad. Pre špeciálne panely nastav v Zebra ovládači správny panel, režim Bitmap a požadovaný 1-bitový BMP/JPG formát. KERTO zatiaľ neposiela samostatné P/S/L dáta priamo do tlačovej hlavy.</p></div><div class="rs-box"><h3>Náhľad vybraného panela</h3><div class="rs-card-preview"><canvas id="rsPreviewCanvas" aria-label="Simulácia vybraného panela"></canvas><span class="rs-empty" id="rsPreviewEmpty" hidden></span></div><div class="rs-tools"><button type="button" data-rs-side="front">Predná strana</button><button type="button" data-rs-side="back">Zadná strana</button><button type="button" id="rsRefresh">Obnoviť náhľad</button></div><p class="rs-muted">Zobrazenie približuje charakter panelu, nie presnú fyzickú farbu, intenzitu, UV odozvu ani výsledok laminácie. Skutočný výsledok závisí od karty, ovládača, profilu a pásky.</p></div></div><div class="rs-box" style="margin-top:12px"><h3>Panely a ich úlohy</h3><div class="rs-panel-list" id="rsPanelList"></div><div class="rs-note">Zaškrtávacie políčka slúžia na evidenciu vrstiev v návrhu. Samy osebe nemenia konfiguráciu ovládača. Všetky špeciálne bitmapy najprv vytlač na testovacej karte.</div></div><div class="rs-box" style="margin-top:12px"><h3>Riadenie tlačiarne · KERTO ZEBRA CONTROL</h3><p class="rs-muted">Vyber automatickú identifikáciu alebo ručný profil pásky. Ručný profil nastaví požadovaný pracovný režim aplikácie a ovládača; nedokáže obísť autentifikačný čip, chybnú alebo fyzicky nekompatibilnú pásku.</p><label class="rs-muted"><input type="checkbox" id="rsManualRibbon"> Použiť ručne zvolenú pásku: <b id="rsManualRibbonName">YMCKO</b></label><div class="rs-tools"><button type="button" id="rsCheckPrinter">Overiť tlačiareň</button><button type="button" id="rsApplyProfile">Použiť profil pásky</button><button type="button" class="primary" id="rsSendPrint">Odoslať tlačovú úlohu</button></div><div id="rsControlStatus"></div><pre id="rsDeviceResult" class="rs-muted" style="white-space:pre-wrap;overflow-wrap:anywhere">Čaká sa na výber režimu.</pre><div class="rs-note">Pri chybe 5001/5002 treba skontrolovať stav pásky, autentifikačný čip, part number a kompatibilitu SKU. Ručný výber je softvérový profil, nie obídenie kontroly hardvéru.</div></div><div class="rs-box" style="margin-top:12px"><h3>Odporúčané výrobné triky</h3><div class="rs-panel-list"><div class="rs-panel-row"><span>✦</span><div><b>Skrytý perleťový znak</b><small>YMCPKO · priprav samostatnú masku loga/ornamentu pre P panel; K a P prvky drž oddelene, aby sa neprekrývali.</small></div></div><div class="rs-panel-row"><span>◇</span><div><b>Metalický strieborný podtlač</b><small>SrDYMCKO · vytlač strieborný tvar pod farebnou grafikou a uprav intenzitu podľa testovacieho výtlačku.</small></div></div><div class="rs-panel-row"><span>◎</span><div><b>UV watermark</b><small>YMCKLL · bitmapový motív na L paneli môže vytvoriť nenápadný bezpečnostný prvok viditeľný/fluoreskujúci pod UV svetlom.</small></div></div><div class="rs-panel-row"><span>▤</span><div><b>Ostré QR a mikrotext</b><small>K alebo KrO · čiernu živicu používaj pre ostré hrany; udrž vysoký kontrast a otestuj minimálnu veľkosť.</small></div></div><div class="rs-panel-row"><span>◌</span><div><b>Ochranný lesk a výrezy</b><small>O / L · vyber plnú plochu alebo bitmapu/definované oblasti v ovládači; nechaj voľné miesta pre čip a magnetický prúžok podľa hardvéru.</small></div></div><div class="rs-panel-row"><span>✧</span><div><b>Skutočná holografická fólia</b><small>Nie je to panel farbiacej pásky ZC300. Vyžaduje kompatibilný holografický laminát/overlay a príslušný laminovací modul alebo externý proces. Náhľad v KERTO je iba simulácia.</small></div></div></div></div>';
 const bars=Array.from(host.querySelectorAll(':scope > .member-toolbar'));host.insertBefore(section,bars[1]||host.children[2]||null);
 $('rsRibbonSelect').addEventListener('change',showRibbon);
 $('rsRibbonSelect').addEventListener('change',()=>{if($('rsManualRibbonName'))$('rsManualRibbonName').textContent=current});
 $('rsCheckPrinter').addEventListener('click',checkPrinter);
 $('rsApplyProfile').addEventListener('click',applyProfile);
 $('rsSendPrint').addEventListener('click',sendPrintJob);
 renderControlStatus();
 section.addEventListener('change',e=>{const box=e.target.closest('[data-rs-enabled]');if(box){if(box.checked)enabledPanels.add(box.dataset.rsEnabled);else enabledPanels.delete(box.dataset.rsEnabled);drawPreview()}});
 section.addEventListener('click',e=>{
  const sel=e.target.closest('[data-rs-select]');if(sel){activePanel=sel.dataset.rsSelect;renderPanels();return}
  const side=e.target.closest('[data-rs-side]');if(side){previewSide=side.dataset.rsSide;drawPreview();return}
  if(e.target.id==='rsExportMask')exportMask();
  if(e.target.id==='rsRefresh')drawPreview();
 });
 $('rsBitmapFile').addEventListener('change',e=>{const f=e.target.files?.[0];if(!f)return;bitmapName=f.name;const url=URL.createObjectURL(f),im=new Image();im.onload=()=>{bitmap=im;drawPreview()};im.src=url});
 const observer=new MutationObserver(()=>{if($('psPreviewFront')?.src)drawPreview()});
 const front=$('psPreviewFront');if(front)observer.observe(front,{attributes:true,attributeFilter:['src','hidden']});
 const back=$('psPreviewBack');if(back)observer.observe(back,{attributes:true,attributeFilter:['src','hidden']});
 showRibbon();
}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',init);else init();
const mo=new MutationObserver(()=>{if($('printStudioScreen')&&!$('ribbonStudio'))init()});
if(document.body)mo.observe(document.body,{childList:true,subtree:true});
})();