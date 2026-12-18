/* BLIZZTOON local studio: project editing, offline panel artwork, reader navigation and portable backups. */
(() => {
  "use strict";
  const $ = (s) => document.querySelector(s);
  const DB_NAME = "blizztoon-media";
  const STORE = "panel-art";
  const read = () => { try { return JSON.parse(localStorage.getItem("blizztoon.projects") || "[]"); } catch { return []; } };
  const write = (items) => localStorage.setItem("blizztoon.projects", JSON.stringify(items));
  const esc = (s) => String(s ?? "").replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
  const idOf = p => String(p.id);
  let activeChapter = 0;
  let activeProject = null;
  let drawToken = 0;
  const mediaKey = (project, chapter, panel) => [project, chapter, panel].join("::");
  const apiBase = () => (localStorage.getItem("blizztoon.apiBaseUrl") || "").replace(/\/$/, "");
  window.blizztoonApiUrl = path => apiBase() + path;
  function installApiSettings() {
    const studio = $("#studio .section");
    if (!studio || $("#bt-api-settings")) return;
    const panel = document.createElement("div");
    panel.id = "bt-api-settings"; panel.className = "feature"; panel.style.marginTop = "16px";
    panel.innerHTML = '<h2>Connexion du moteur IA</h2><p class="muted">Adresse HTTPS du serveur BLIZZTOON déployé. Laisse vide si le serveur est sur le même domaine.</p><label class="label">URL du backend</label><input class="field" id="bt-api-base" type="url" placeholder="https://ton-projet.vercel.app"><button id="bt-api-save" type="button">Enregistrer l’adresse</button><p class="muted" style="font-size:12px">Les clés API restent sur le serveur, jamais dans l’application Android.</p>';
    studio.appendChild(panel); $("#bt-api-base").value = apiBase();
    $("#bt-api-save").onclick = () => { const value=$("#bt-api-base").value.trim().replace(/\/$/,""); if(value && !/^https:\/\//i.test(value)){toast("Utilise une adresse HTTPS valide.");return;} localStorage.setItem("blizztoon.apiBaseUrl",value);toast("Adresse du moteur enregistrée."); };
  }
  function db() {
    return new Promise((resolve, reject) => {
      if (!("indexedDB" in window)) return reject(new Error("Le stockage média hors ligne n’est pas disponible sur cet appareil."));
      const req = indexedDB.open(DB_NAME, 1);
      req.onupgradeneeded = () => { if (!req.result.objectStoreNames.contains(STORE)) req.result.createObjectStore(STORE); };
      req.onsuccess = () => resolve(req.result);
      req.onerror = () => reject(req.error || new Error("Ouverture du stockage impossible."));
    });
  }
  async function mediaGet(key) {
    const d = await db();
    return new Promise((resolve, reject) => { const r=d.transaction(STORE).objectStore(STORE).get(key); r.onsuccess=()=>resolve(r.result||null); r.onerror=()=>reject(r.error); });
  }
  async function mediaPut(key, blob) {
    const d = await db();
    return new Promise((resolve, reject) => { const tx=d.transaction(STORE,"readwrite"); tx.objectStore(STORE).put(blob,key); tx.oncomplete=()=>resolve(); tx.onerror=()=>reject(tx.error); });
  }
  async function mediaDelete(key) {
    const d = await db();
    return new Promise((resolve, reject) => { const tx=d.transaction(STORE,"readwrite"); tx.objectStore(STORE).delete(key); tx.oncomplete=()=>resolve(); tx.onerror=()=>reject(tx.error); });
  }
  async function mediaEntries() {
    const d=await db();
    return new Promise((resolve,reject)=>{const tx=d.transaction(STORE);const s=tx.objectStore(STORE);const keys=s.getAllKeys(),values=s.getAll();tx.oncomplete=()=>resolve(keys.result.map((k,i)=>({key:k,blob:values.result[i]})));tx.onerror=()=>reject(tx.error);});
  }
  function fileAsDataURL(blob) {
    return new Promise((resolve,reject)=>{const r=new FileReader();r.onload=()=>resolve(r.result);r.onerror=()=>reject(r.error);r.readAsDataURL(blob);});
  }
  function dataURLBlob(url) {
    const [meta,data]=url.split(",");
    const mime=(meta.match(/data:([^;]+)/)||[])[1]||"image/png";
    const raw=atob(data);const bytes=new Uint8Array(raw.length);
    for(let i=0;i<raw.length;i++)bytes[i]=raw.charCodeAt(i);
    return new Blob([bytes],{type:mime});
  }
  function ensureTools() {
    const section=$("#library .section"); if(!section||$("#blizztoon-tools"))return;
    const tools=document.createElement("div");tools.id="blizztoon-tools";tools.className="row";tools.style.margin="12px 0";
    tools.innerHTML='<button id="bt-export">Exporter projets + illustrations</button><button id="bt-import">Importer une sauvegarde</button><input id="bt-file" type="file" accept="application/json,.json" hidden>';
    section.insertBefore(tools,$("#projects"));
    $("#bt-export").onclick=async()=>{
      try{
        const artwork=[];
        for(const item of await mediaEntries()) artwork.push({key:item.key,data:await fileAsDataURL(item.blob)});
        const backup={format:"BLIZZTOON_BACKUP_V2",createdAt:new Date().toISOString(),projects:read(),artwork};
        const blob=new Blob([JSON.stringify(backup)],{type:"application/json"});
        const url=URL.createObjectURL(blob);const a=document.createElement("a");a.href=url;a.download="BLIZZTOON-complete-backup.json";a.click();setTimeout(()=>URL.revokeObjectURL(url),1500);
        toast("Sauvegarde complète exportée.");
      }catch(e){toast(e.message||"Export impossible.");}
    };
    $("#bt-import").onclick=()=>$("#bt-file").click();
    $("#bt-file").onchange=async e=>{
      const file=e.target.files?.[0];if(!file)return;
      try{
        const data=JSON.parse(await file.text());const incoming=Array.isArray(data)?data:data.projects;
        if(!Array.isArray(incoming)||incoming.some(p=>!p||typeof p.title!=="string"||!p.id))throw new Error("Format de sauvegarde invalide.");
        const map=new Map(read().map(p=>[idOf(p),p]));incoming.forEach(p=>map.set(idOf(p),p));write([...map.values()]);
        if(Array.isArray(data.artwork))for(const art of data.artwork){if(typeof art.key==="string"&&typeof art.data==="string"&&art.data.startsWith("data:image/"))await mediaPut(art.key,dataURLBlob(art.data));}
        renderLibrary();toast("Projets et illustrations importés.");
      }catch(err){toast(err.message||"Import impossible.");}
      e.target.value="";
    };
  }
  function renderLibrary(){
    ensureTools();const target=$("#projects");if(!target)return;
    const items=read();
    target.innerHTML=items.length?items.map(p=>'<article class="card"><div class="cover '+(p.genre==="Romance"?"romance":p.genre==="Science-fiction"?"cyber":"")+'"><strong>'+esc(p.title)+'</strong></div><div class="cardbody"><h3>'+esc(p.title)+'</h3><span class="muted">'+esc(p.genre||"Manhwa")+' · '+(p.chapters?.length||0)+' chapitre(s)</span><div class="row" style="margin-top:10px"><button data-read="'+esc(p.id)+'">Lire</button><button data-edit="'+esc(p.id)+'">Modifier</button><button data-delete="'+esc(p.id)+'">Supprimer</button></div></div></article>').join(""):'<div class="empty" style="grid-column:1/-1">Aucun projet enregistré. Crée ton premier manhwa dans AI Studio.</div>';
    target.querySelectorAll("[data-read]").forEach(b=>b.onclick=()=>window.openReader(b.dataset.read));
    target.querySelectorAll("[data-edit]").forEach(b=>b.onclick=()=>editProject(b.dataset.edit));
    target.querySelectorAll("[data-delete]").forEach(b=>b.onclick=async()=>{
      const p=read().find(x=>idOf(x)===b.dataset.delete);if(!p||!confirm('Supprimer définitivement « '+p.title+' » de cet appareil ?'))return;
      write(read().filter(x=>idOf(x)!==b.dataset.delete));
      try{for(const item of await mediaEntries())if(String(item.key).startsWith(b.dataset.delete+"::"))await mediaDelete(item.key);}catch{}
      renderLibrary();toast("Projet et médias supprimés.");
    });
  }
  function editProject(id){
    const p=read().find(x=>idOf(x)===String(id));if(!p)return;
    let editor=$("#bt-editor");if(!editor){editor=document.createElement("div");editor.id="bt-editor";editor.className="feature";$("#library .section").insertBefore(editor,$("#projects"));}
    editor.innerHTML='<div class="sectionhead"><h2>Éditeur de projet</h2><button id="bt-close">Fermer</button></div><label class="label">Titre</label><input class="field" id="bt-title" value="'+esc(p.title)+'"><label class="label">Résumé</label><textarea class="field" id="bt-summary">'+esc(p.synopsis||p.logline||"")+'</textarea><label class="label">Bible de l’univers</label><textarea class="field" id="bt-world">'+esc(p.worldBible||p.bible?.world||"")+'</textarea><label class="label">Personnages (JSON modifiable)</label><textarea class="field" id="bt-cast" style="min-height:150px;font-family:monospace">'+esc(JSON.stringify(p.cast||[],null,2))+'</textarea><label class="label">Chapitres et cases (JSON modifiable)</label><textarea class="field" id="bt-chapters" style="min-height:240px;font-family:monospace">'+esc(JSON.stringify(p.chapters||[],null,2))+'</textarea><button class="primary" id="bt-save">Enregistrer les modifications</button><p class="muted" style="font-size:12px">Les illustrations associées aux cases sont conservées séparément sur cet appareil et incluses dans la sauvegarde complète.</p>';
    $("#bt-close").onclick=()=>editor.remove();
    $("#bt-save").onclick=()=>{
      try{
        const cast=JSON.parse($("#bt-cast").value),chapters=JSON.parse($("#bt-chapters").value);
        if(!Array.isArray(cast)||!Array.isArray(chapters))throw new Error("Personnages et chapitres doivent être des tableaux JSON.");
        const items=read(),i=items.findIndex(x=>idOf(x)===String(id));if(i<0)return;
        items[i]={...items[i],title:$("#bt-title").value.trim()||"Sans titre",synopsis:$("#bt-summary").value,worldBible:$("#bt-world").value,cast,chapters,updatedAt:new Date().toISOString()};
        write(items);renderLibrary();toast("Modifications enregistrées.");editProject(id);
      }catch(err){toast("JSON invalide : "+err.message);}
    };
    editor.scrollIntoView({behavior:"smooth",block:"start"});
  }
  const baseReader=window.openReader;
  window.openReader= function(id){
    const p=read().find(x=>idOf(x)===String(id));
    if(!p||!Array.isArray(p.chapters)||!p.chapters.length)return baseReader(id);
    activeProject=id;activeChapter=0;drawReader(p);
  };
  async function drawReader(p){
    const token=++drawToken,chapters=p.chapters||[],ch=chapters[activeChapter]||chapters[0],panels=ch.panels||[];
    go("reader");
    const options=chapters.map((x,i)=>'<option value="'+i+'" '+(i===activeChapter?"selected":"")+'>Chapitre '+(x.number||i+1)+' · '+esc(x.title)+'</option>').join("");
    $("#readercontent").innerHTML='<div class="eyebrow">BLIZZTOON READER · '+esc(p.genre||"MANHWA")+'</div><h1>'+esc(p.title)+'</h1><p class="muted">'+esc(p.synopsis||p.logline||"")+'</p><label class="label">Navigation des chapitres</label><select class="field" id="bt-chapter-select">'+options+'</select><h2>'+esc(ch.title||"Chapitre")+'</h2><p class="muted">'+esc(ch.summary||"")+'</p><div class="chapter" id="bt-panels">'+panels.map((x,i)=>'<section class="panelart" style="display:block;text-align:left"><div class="eyebrow">CASE '+(i+1)+' · '+esc(x.shot||"SCENE")+'</div><p>'+esc(x.visualPrompt||x.composition||x.description||"")+'</p><div class="bt-art" id="bt-art-'+i+'"></div><div class="row"><label class="label">Illustration locale <input type="file" accept="image/*" data-art="'+i+'" style="display:block;max-width:100%;margin-top:6px"></label><button data-generate-art="'+i+'" type="button">Générer avec IA</button><button data-remove-art="'+i+'" type="button">Retirer l’image</button></div></section>'+(x.narration?'<div class="bubble">'+esc(x.narration)+'</div>':"")+(Array.isArray(x.dialogue)?x.dialogue:(typeof x.dialogue==="string"?[{speaker:"",text:x.dialogue}]:[])).map(d=>'<div class="bubble">'+(d.speaker?'<b>'+esc(d.speaker)+':</b> ':"")+esc(d.text)+'</div>').join("")+(x.sfx?'<div class="eyebrow" style="text-align:center;padding:8px">'+esc(x.sfx)+'</div>':"")).join("")+'</div><div class="row"><button id="bt-prev" '+(activeChapter===0?"disabled":"")+'>← Précédent</button><button id="bt-next" '+(activeChapter>=chapters.length-1?"disabled":"")+'>Suivant →</button></div><div class="notice" style="margin-top:12px">Les images ajoutées depuis la galerie sont stockées hors ligne sur cet appareil. La génération IA utilise Gemini Nano Banana avec la clé serveur déjà configurée, sous réserve de l’accès au modèle et du quota.</div>';
    $("#bt-chapter-select").onchange=e=>{activeChapter=Number(e.target.value);drawReader(p);};
    $("#bt-prev").onclick=()=>{activeChapter=Math.max(0,activeChapter-1);drawReader(p);};
    $("#bt-next").onclick=()=>{activeChapter=Math.min(chapters.length-1,activeChapter+1);drawReader(p);};
    const keyFor=i=>mediaKey(p.id,ch.id||("chapter-"+(activeChapter+1)),i);
    for(let i=0;i<panels.length;i++){
      try{
        const blob=await mediaGet(keyFor(i));if(token!==drawToken)return;
        if(blob){const url=URL.createObjectURL(blob);const holder=$("#bt-art-"+i);if(holder){holder.innerHTML='<img alt="Illustration de la case '+(i+1)+'" src="'+url+'" style="display:block;width:100%;height:auto;max-height:640px;object-fit:contain;border-radius:12px">';holder.dataset.objectUrl=url;}}
      }catch{}
    }
    $("#readercontent").querySelectorAll("[data-generate-art]").forEach(btn=>btn.onclick=async()=>{
      const index=Number(btn.dataset.generateArt),panel=panels[index];
      const castGuide=(p.cast||[]).map(c=>[c.name,c.role,c.appearance,c.personality].filter(Boolean).join(" | ")).join("\n");
      const prompt=["Create one original premium full-colour Korean vertical manhwa panel. Keep character appearance consistent with the character reference descriptions below. Respect the described shot and scene. No lettering, no captions, no watermark.", "CHARACTER DESIGN BIBLE:\n"+castGuide, "PANEL COMPOSITION: "+(panel.visualPrompt||panel.composition||panel.description||""), "SHOT: "+(panel.shot||""), "NARRATION: "+(panel.narration||""),...(Array.isArray(panel.dialogue)?panel.dialogue.map(d=>"Dialogue context, do not render text: "+d.speaker+": "+d.text):[])].filter(Boolean).join("\n\n");
      btn.disabled=true;btn.textContent="Création…";
      try{const response=await fetch(window.blizztoonApiUrl("/api/generate-image"),{method:"POST",headers:{"Content-Type":"application/json"},body:JSON.stringify({prompt})});const data=await response.json();if(!response.ok)throw new Error(data.error||"Service image indisponible.");let blob;if(data.image)blob=dataURLBlob(data.image);else if(data.imageUrl){const ir=await fetch(data.imageUrl);if(!ir.ok)throw new Error("Téléchargement de l’image impossible.");blob=await ir.blob();}else throw new Error("Aucune image reçue.");await mediaPut(keyFor(index),blob);toast("Illustration IA enregistrée.");drawReader(p);}catch(error){toast(error.message||"Génération impossible.");}finally{btn.disabled=false;btn.textContent="Générer avec IA";}
    });
    $("#readercontent").querySelectorAll("[data-art]").forEach(input=>input.onchange=async e=>{
      const file=e.target.files?.[0];if(!file)return;
      if(!file.type.startsWith("image/")){toast("Choisis un fichier image.");return;}
      if(file.size>12*1024*1024){toast("Image trop lourde. Limite : 12 Mo.");return;}
      try{await mediaPut(keyFor(Number(input.dataset.art)),file);toast("Illustration enregistrée hors ligne.");drawReader(p);}catch(err){toast(err.message||"Enregistrement impossible.");}
    });
    $("#readercontent").querySelectorAll("[data-remove-art]").forEach(btn=>btn.onclick=async()=>{try{await mediaDelete(keyFor(Number(btn.dataset.removeArt)));toast("Illustration retirée.");drawReader(p);}catch(err){toast(err.message||"Suppression impossible.");}});
  }
  const originalRender=window.render;
  window.render=function(){if(typeof originalRender==="function")originalRender();renderLibrary();};
  installApiSettings();
  renderLibrary();
})();
