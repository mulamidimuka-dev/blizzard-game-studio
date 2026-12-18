/* BLIZZTOON Reader Plus: favorites, search, resume, chapter bookmarks and offline HTML export. */
(() => {
"use strict";
const $=s=>document.querySelector(s), STORE="blizztoon.reader.v1";
const read=()=>{try{return JSON.parse(localStorage.getItem(STORE)||"{}")}catch{return {}}};
const save=x=>localStorage.setItem(STORE,JSON.stringify(x));
const state=read();
const projects=()=>{try{return JSON.parse(localStorage.getItem("blizztoon.projects")||"[]")}catch{return []}};
const esc=s=>String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
function projectIdFromCard(card){return card.querySelector("[data-read]")?.dataset.read||card.querySelector("[data-edit]")?.dataset.edit||""}
function toolbar(){
 const section=$("#library .section"),target=$("#projects");if(!section||!target||$("#bt-reader-plus"))return;
 const bar=document.createElement("div");bar.id="bt-reader-plus";bar.className="feature";bar.style.margin="14px 0";
 bar.innerHTML='<label class="label" for="bt-library-search">Rechercher dans ma bibliothèque</label><input class="field" id="bt-library-search" placeholder="Titre, genre, personnage…"><div class="row"><button id="bt-fav-filter" aria-pressed="false">☆ Favoris seulement</button><button id="bt-resume">▶ Reprendre ma lecture</button></div><p class="muted" id="bt-reader-stats" style="font-size:12px;margin:8px 0 0"></p>';
 section.insertBefore(bar,target);
 $("#bt-library-search").oninput=filter;
 $("#bt-fav-filter").onclick=()=>{state.onlyFavorites=!state.onlyFavorites;save(state);$("#bt-fav-filter").setAttribute("aria-pressed",String(!!state.onlyFavorites));$("#bt-fav-filter").textContent=state.onlyFavorites?"★ Afficher tout":"☆ Favoris seulement";filter()};
 $("#bt-resume").onclick=()=>{const p=state.lastProject;if(!p||!projects().some(x=>String(x.id)===String(p))){toast("Aucune lecture à reprendre.");return}window.openReader(p)};
}
function filter(){
 const q=($("#bt-library-search")?.value||"").toLocaleLowerCase();
 document.querySelectorAll("#projects .card").forEach(card=>{
  const id=projectIdFromCard(card),p=projects().find(x=>String(x.id)===String(id));
  const text=[card.textContent,p?.synopsis,p?.prompt,...(p?.cast||[]).map(c=>c.name)].join(" ").toLocaleLowerCase();
  card.hidden=!!(q&&!text.includes(q))||!!(state.onlyFavorites&&!state.favorites?.includes(id));
 });
 updateStats();
}
function updateStats(){
 const el=$("#bt-reader-stats");if(!el)return;
 const all=projects(),favs=state.favorites||[];
 el.textContent=all.length+" projet(s) · "+favs.length+" favori(s) · "+(state.lastProject?"lecture récente disponible":"aucune lecture récente");
}
function decorateCards(){
 const target=$("#projects");if(!target)return;
 target.querySelectorAll(".card").forEach(card=>{
  const id=projectIdFromCard(card);if(!id||card.querySelector("[data-fav]"))return;
  const fav=(state.favorites||[]).includes(id),row=card.querySelector(".row");
  if(!row)return;
  const b=document.createElement("button");b.dataset.fav=id;b.textContent=fav?"★ Favori":"☆ Ajouter aux favoris";b.setAttribute("aria-pressed",String(fav));
  b.onclick=()=>{const list=new Set(state.favorites||[]);if(list.has(id))list.delete(id);else list.add(id);state.favorites=[...list];save(state);b.textContent=list.has(id)?"★ Favori":"☆ Ajouter aux favoris";b.setAttribute("aria-pressed",String(list.has(id)));filter()};
  row.appendChild(b);
 });
 filter();
}
function continuityAudit(p){
 const problems=[],ids=new Set();
 (p.cast||[]).forEach((c,i)=>{if(!c.id)problems.push("Personnage "+(c.name||i+1)+" sans identifiant canonique.");else if(ids.has(c.id))problems.push("Identifiant de personnage dupliqué : "+c.id);else ids.add(c.id)});
 (p.chapters||[]).forEach((ch,i)=>{
  if(Number(ch.number||i+1)!==i+1)problems.push("Ordre du chapitre "+(i+1)+" à vérifier.");
  if(!Array.isArray(ch.panels)||!ch.panels.length)problems.push("Chapitre "+(i+1)+" sans cases.");
  (ch.panels||[]).forEach((panel,j)=>{if(!(panel.visualPrompt||panel.composition||panel.description))problems.push("Chapitre "+(i+1)+", case "+(j+1)+" sans description visuelle.");});
 });
 return problems;
}
function addAudit(){
 const section=$("#library .section"),target=$("#projects");if(!section||!target||$("#bt-audit"))return;
 const b=document.createElement("button");b.id="bt-audit";b.style.margin="0 0 12px";b.textContent="✓ Vérifier la continuité des projets";
 section.insertBefore(b,target);
 b.onclick=()=>{
  const all=projects();if(!all.length){toast("Aucun projet à vérifier.");return}
  const reports=all.map(p=>({p,issues:continuityAudit(p)}));
  const issues=reports.reduce((n,x)=>n+x.issues.length,0);
  const box=document.createElement("div");box.className="notice";box.style.marginBottom="12px";
  box.innerHTML="<b>Audit local de structure</b><br>"+reports.map(x=>"<p><b>"+esc(x.p.title)+"</b> : "+(x.issues.length?x.issues.map(esc).join("<br>"):"aucun problème structurel détecté")+"</p>").join("")+"<b>"+issues+" point(s) à corriger.</b>";
  $("#bt-audit-result")?.remove();box.id="bt-audit-result";section.insertBefore(box,target);
 };
}
async function panelArtworkData(projectId,chapterId,panelIndex){
 const key=[projectId,chapterId,panelIndex].join("::");
 const db=await new Promise((resolve,reject)=>{
  const request=indexedDB.open("blizztoon-media",1);
  request.onsuccess=()=>resolve(request.result);
  request.onerror=()=>reject(request.error||new Error("Stockage des illustrations inaccessible."));
 });
 try{
  const blob=await new Promise((resolve,reject)=>{
   const request=db.transaction("panel-art").objectStore("panel-art").get(key);
   request.onsuccess=()=>resolve(request.result||null);
   request.onerror=()=>reject(request.error||new Error("Lecture de l’illustration impossible."));
  });
  if(!blob)return "";
  return await new Promise((resolve,reject)=>{
   const reader=new FileReader();
   reader.onload=()=>resolve(String(reader.result||""));
   reader.onerror=()=>reject(reader.error||new Error("Conversion de l’illustration impossible."));
   reader.readAsDataURL(blob);
  });
 }finally{db.close();}
}
async function exportChapter(p,index){
 const ch=p.chapters?.[index];if(!ch)return;
 const chapterId=ch.id||("chapter-"+(index+1));
 const panels=await Promise.all((ch.panels||[]).map(async(x,i)=>{
  let artwork="";
  try{artwork=await panelArtworkData(p.id,chapterId,i)}catch{}
  return "<article class='panel'><h3>Case "+(i+1)+"</h3>"+(artwork?"<img alt='Illustration de la case "+(i+1)+"' src='"+artwork+"' style='display:block;width:100%;height:auto;border-radius:12px;margin:12px 0'>":"")+"<p>"+esc(x.visualPrompt||x.composition||x.description||"")+"</p>"+(x.narration?"<p>"+esc(x.narration)+"</p>":"")+(Array.isArray(x.dialogue)?x.dialogue.map(d=>"<blockquote><b>"+esc(d.speaker)+":</b> "+esc(d.text)+"</blockquote>").join(""):typeof x.dialogue==="string"?"<blockquote>"+esc(x.dialogue)+"</blockquote>":"")+(x.sfx?"<p><i>"+esc(x.sfx)+"</i></p>":"")+"</article>";
 })).then(items=>items.join(""));
 const html="<!doctype html><html lang='fr'><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>"+esc(p.title)+" · "+esc(ch.title)+"</title><style>body{max-width:720px;margin:2rem auto;padding:0 1rem;background:#101510;color:#f5fff6;font:17px system-ui;line-height:1.6}.panel{padding:1.2rem;margin:1rem 0;background:#1b2a20;border-radius:14px}blockquote{background:#e8f5eb;color:#142219;padding:1rem;border-radius:14px}h1{color:#d9b65b}img{object-fit:contain}</style><h1>"+esc(p.title)+"</h1><h2>"+esc(ch.title||"Chapitre "+(index+1))+"</h2><p>"+esc(ch.summary||"")+"</p>"+panels+"</html>";
 const a=document.createElement("a"),url=URL.createObjectURL(new Blob([html],{type:"text/html;charset=utf-8"}));a.href=url;a.download=(p.title+"-chapitre-"+(index+1)+".html").replace(/[^\\p{L}\\p{N}._-]+/gu,"-");a.click();setTimeout(()=>URL.revokeObjectURL(url),1500);toast("Chapitre HTML exporté avec ses illustrations disponibles.");
}
const baseOpen=window.openReader;
if(typeof baseOpen==="function")window.openReader=function(id){
 state.lastProject=String(id);state.lastOpenedAt=new Date().toISOString();save(state);return baseOpen(id);
};
const observer=new MutationObserver(()=>{decorateCards();addAudit()});
observer.observe(document.body,{childList:true,subtree:true});
document.addEventListener("change",e=>{
 if(e.target?.id==="bt-chapter-select"){
  state.lastChapter=Number(e.target.value)||0;save(state);
 }
});
const readerObserver=new MutationObserver(()=>{
 const host=$("#readercontent");if(!host||!host.querySelector("#bt-chapter-select")||host.querySelector("#bt-export-chapter"))return;
 const select=$("#bt-chapter-select"),p=projects().find(x=>String(x.id)===String(state.lastProject));
 if(!p)return;
 const index=Number(select.value)||0,tools=document.createElement("div");tools.className="row";tools.style.margin="12px 0";
 tools.innerHTML='<button id="bt-export-chapter">⇩ Exporter ce chapitre en HTML</button><button id="bt-bookmark-chapter">☆ Marquer ce chapitre</button>';
 host.querySelector("#bt-panels")?.after(tools);
 $("#bt-export-chapter").onclick=()=>exportChapter(p,index);
 const key=String(p.id)+"::"+index,marked=(state.bookmarks||[]).includes(key);
 $("#bt-bookmark-chapter").textContent=marked?"★ Chapitre marqué":"☆ Marquer ce chapitre";
 $("#bt-bookmark-chapter").onclick=()=>{const set=new Set(state.bookmarks||[]);if(set.has(key))set.delete(key);else set.add(key);state.bookmarks=[...set];save(state);$("#bt-bookmark-chapter").textContent=set.has(key)?"★ Chapitre marqué":"☆ Marquer ce chapitre"};
});
readerObserver.observe(document.body,{childList:true,subtree:true});
toolbar();decorateCards();addAudit();
window.BLIZZTOON_READER_PLUS={audit:continuityAudit,getState:()=>({...state})};
})();