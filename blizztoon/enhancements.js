/* BLIZZTOON local studio upgrade: project management, editing, chapter navigation and backups. */
(() => {
  "use strict";
  const $ = (s) => document.querySelector(s);
  const read = () => { try { return JSON.parse(localStorage.getItem("blizztoon.projects") || "[]"); } catch { return []; } };
  const write = (items) => localStorage.setItem("blizztoon.projects", JSON.stringify(items));
  const esc2 = (s) => String(s ?? "").replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
  const idOf = (p) => String(p.id);
  let activeChapter = 0;
  let activeProject = null;

  function ensureTools() {
    const section = $("#library .section");
    if (!section || $("#blizztoon-tools")) return;
    const tools = document.createElement("div");
    tools.id = "blizztoon-tools";
    tools.className = "row";
    tools.style.margin = "12px 0";
    tools.innerHTML = '<button id="bt-export">Exporter une sauvegarde</button><button id="bt-import">Importer une sauvegarde</button><input id="bt-file" type="file" accept="application/json,.json" hidden>';
    section.insertBefore(tools, $("#projects"));
    $("#bt-export").onclick = () => {
      const blob = new Blob([JSON.stringify({format:"BLIZZTOON_BACKUP_V1",projects:read()}, null, 2)], {type:"application/json"});
      const url = URL.createObjectURL(blob); const a = document.createElement("a");
      a.href = url; a.download = "BLIZZTOON-backup.json"; a.click(); setTimeout(() => URL.revokeObjectURL(url), 1000);
    };
    $("#bt-import").onclick = () => $("#bt-file").click();
    $("#bt-file").onchange = async (e) => {
      const file = e.target.files?.[0]; if (!file) return;
      try {
        const data = JSON.parse(await file.text());
        const incoming = Array.isArray(data) ? data : data.projects;
        if (!Array.isArray(incoming) || incoming.some(p => !p || typeof p.title !== "string" || !p.id)) throw new Error("Format de sauvegarde invalide.");
        const current = read(); const map = new Map(current.map(p => [idOf(p), p]));
        incoming.forEach(p => map.set(idOf(p), p)); write([...map.values()]); renderLibrary();
        toast("Sauvegarde importée.");
      } catch (err) { toast(err.message || "Import impossible."); }
      e.target.value = "";
    };
  }

  function renderLibrary() {
    ensureTools();
    const target = $("#projects"); if (!target) return;
    const items = read();
    target.innerHTML = items.length ? items.map(p => '<article class="card"><div class="cover '+(p.genre==="Romance"?"romance":p.genre==="Science-fiction"?"cyber":"")+'"><strong>'+esc2(p.title)+'</strong></div><div class="cardbody"><h3>'+esc2(p.title)+'</h3><span class="muted">'+esc2(p.genre||"Manhwa")+' · '+(p.chapters?.length||0)+' chapitre(s)</span><div class="row" style="margin-top:10px"><button data-read="'+esc2(p.id)+'">Lire</button><button data-edit="'+esc2(p.id)+'">Modifier</button><button data-delete="'+esc2(p.id)+'">Supprimer</button></div></div></article>').join("") : '<div class="empty" style="grid-column:1/-1">Aucun projet enregistré. Crée ton premier manhwa dans AI Studio.</div>';
    target.querySelectorAll("[data-read]").forEach(b => b.onclick = () => window.openReader(b.dataset.read));
    target.querySelectorAll("[data-edit]").forEach(b => b.onclick = () => editProject(b.dataset.edit));
    target.querySelectorAll("[data-delete]").forEach(b => b.onclick = () => {
      const p = read().find(x => idOf(x) === b.dataset.delete); if (!p || !confirm('Supprimer définitivement « '+p.title+' » de cet appareil ?')) return;
      write(read().filter(x => idOf(x) !== b.dataset.delete)); renderLibrary(); toast("Projet supprimé.");
    });
  }

  function editProject(id) {
    const p = read().find(x => idOf(x) === String(id)); if (!p) return;
    activeProject = id;
    let editor = $("#bt-editor");
    if (!editor) { editor = document.createElement("div"); editor.id = "bt-editor"; editor.className = "feature"; $("#library .section").insertBefore(editor, $("#projects")); }
    const chapterJson = JSON.stringify(p.chapters || [], null, 2);
    editor.innerHTML = '<div class="sectionhead"><h2>Éditeur de projet</h2><button id="bt-close">Fermer</button></div><label class="label">Titre</label><input class="field" id="bt-title" value="'+esc2(p.title)+'"><label class="label">Résumé</label><textarea class="field" id="bt-summary">'+esc2(p.synopsis||p.logline||"")+'</textarea><label class="label">Bible de l’univers</label><textarea class="field" id="bt-world">'+esc2(p.worldBible||p.bible?.world||"")+'</textarea><label class="label">Personnages (JSON modifiable)</label><textarea class="field" id="bt-cast" style="min-height:150px;font-family:monospace">'+esc2(JSON.stringify(p.cast||[],null,2))+'</textarea><label class="label">Chapitres et cases (JSON modifiable)</label><textarea class="field" id="bt-chapters" style="min-height:240px;font-family:monospace">'+esc2(chapterJson)+'</textarea><button class="primary" id="bt-save">Enregistrer les modifications</button><p class="muted" style="font-size:12px">Les champs personnages et chapitres acceptent du JSON valide. Une copie de sauvegarde est disponible dans la bibliothèque.</p>';
    $("#bt-close").onclick = () => editor.remove();
    $("#bt-save").onclick = () => {
      try {
        const cast = JSON.parse($("#bt-cast").value); const chapters = JSON.parse($("#bt-chapters").value);
        if (!Array.isArray(cast) || !Array.isArray(chapters)) throw new Error("Personnages et chapitres doivent être des tableaux JSON.");
        const items = read(); const index = items.findIndex(x => idOf(x) === String(id)); if (index < 0) return;
        items[index] = {...items[index], title:$("#bt-title").value.trim()||"Sans titre", synopsis:$("#bt-summary").value, worldBible:$("#bt-world").value, cast, chapters, updatedAt:new Date().toISOString()};
        write(items); renderLibrary(); toast("Modifications enregistrées.");
        editProject(id);
      } catch (err) { toast("JSON invalide : "+err.message); }
    };
    editor.scrollIntoView({behavior:"smooth",block:"start"});
  }

  const baseReader = window.openReader;
  window.openReader = function(id) {
    const p = read().find(x => idOf(x) === String(id));
    if (!p || !Array.isArray(p.chapters) || !p.chapters.length) return baseReader(id);
    activeProject = id; activeChapter = 0; drawReader(p);
  };
  function drawReader(p) {
    const chapters = p.chapters || []; const ch = chapters[activeChapter] || chapters[0];
    const panels = ch.panels || [];
    go("reader");
    const options = chapters.map((x,i)=>'<option value="'+i+'" '+(i===activeChapter?'selected':'')+'>Chapitre '+(x.number||i+1)+' · '+esc2(x.title)+'</option>').join("");
    $("#readercontent").innerHTML = '<div class="eyebrow">BLIZZTOON READER · '+esc2(p.genre||"MANHWA")+'</div><h1>'+esc2(p.title)+'</h1><p class="muted">'+esc2(p.synopsis||p.logline||"")+'</p><label class="label">Navigation des chapitres</label><select class="field" id="bt-chapter-select">'+options+'</select><h2>'+esc2(ch.title||"Chapitre")+'</h2><p class="muted">'+esc2(ch.summary||"")+'</p><div class="chapter">'+panels.map((x,i)=>'<div class="panelart"><p><small class="eyebrow">CASE '+(i+1)+' · '+esc2(x.shot||"SCENE")+'</small><br>'+esc2(x.visualPrompt||x.composition||x.description||"")+'</p></div>'+(x.narration?'<div class="bubble">'+esc2(x.narration)+'</div>':"")+(x.dialogue||[]).map(d=>'<div class="bubble"><b>'+esc2(d.speaker)+':</b> '+esc2(d.text)+'</div>').join("")+(x.sfx?'<div class="eyebrow" style="text-align:center;padding:8px">'+esc2(x.sfx)+'</div>':"")).join("")+'</div><div class="row"><button id="bt-prev" '+(activeChapter===0?'disabled':'')+'>← Précédent</button><button id="bt-next" '+(activeChapter>=chapters.length-1?'disabled':'')+'>Suivant →</button></div><div class="notice" style="margin-top:12px">Mode lecteur storyboard : les cases sont affichées à partir des descriptions et dialogues enregistrés. Les illustrations dessinées nécessitent un fournisseur d’images connecté.</div>';
    $("#bt-chapter-select").onchange = e => {activeChapter=Number(e.target.value);drawReader(p);};
    $("#bt-prev").onclick = () => {activeChapter=Math.max(0,activeChapter-1);drawReader(p);};
    $("#bt-next").onclick = () => {activeChapter=Math.min(chapters.length-1,activeChapter+1);drawReader(p);};
  }

  const originalRender = window.render;
  window.render = function(){ if (typeof originalRender === "function") originalRender(); renderLibrary(); };
  renderLibrary();
})();
