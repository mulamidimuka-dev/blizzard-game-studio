/* Profile-first settings and in-app creator manual entry. */
(() => {
  "use strict";
  const $ = (s) => document.querySelector(s);
  const style = document.createElement("style");
  style.textContent = `
    #bt-api-settings{display:none!important}
    .profile-trigger{border:1px solid var(--line);background:transparent;border-radius:50%;width:40px;height:40px;padding:0;font-size:18px}
    .profile-sheet{position:fixed;inset:0;z-index:50;background:#05050bd9;display:none;align-items:flex-end;justify-content:center;padding:14px}
    .profile-sheet.open{display:flex}
    .profile-card{width:min(100%,520px);background:#171725;border:1px solid #39364f;border-radius:22px;padding:20px;box-shadow:0 20px 70px #0009;max-height:85vh;overflow:auto}
    .profile-card h2{margin:0 0 6px}.profile-card .profile-link{display:flex;align-items:center;justify-content:space-between;width:100%;text-align:left;margin-top:9px}
    .profile-card .profile-link span{color:var(--muted);font-size:12px}
    .profile-card .field{margin:6px 0 10px}
  `;
  document.head.appendChild(style);
  function mount(){
    const top = document.querySelector(".top");
    if(!top || $("#bt-profile-trigger")) return;
    const trigger=document.createElement("button");
    trigger.id="bt-profile-trigger";trigger.className="profile-trigger";trigger.type="button";trigger.setAttribute("aria-label","Profil et paramètres");trigger.textContent="☻";
    top.appendChild(trigger);
    const sheet=document.createElement("div");sheet.className="profile-sheet";sheet.id="bt-profile-sheet";
    sheet.innerHTML=`<section class="profile-card" role="dialog" aria-modal="true" aria-label="Profil et paramètres"><div class="sectionhead"><div><div class="eyebrow">ESPACE PERSONNEL</div><h2>Mon profil</h2><p class="muted">Préférences, connexion et aide</p></div><button id="bt-profile-close" type="button">Fermer</button></div><button class="profile-link" id="bt-open-settings" type="button">⚙️ Paramètres <span>Apparence et moteur IA</span></button><button class="profile-link" id="bt-open-manual" type="button">📖 Manuel du créateur <span>30 chapitres intégrés</span></button><div id="bt-settings-panel" hidden><h3>Connexion du moteur IA</h3><p class="muted">Adresse HTTPS du backend BLIZZTOON. Les clés API restent exclusivement côté serveur.</p><label class="label" for="bt-profile-api">URL du serveur</label><input class="field" id="bt-profile-api" type="url" placeholder="https://ton-projet.vercel.app"><button class="primary" id="bt-profile-save" type="button">Enregistrer</button><button id="bt-profile-test" type="button">Tester la connexion</button><p id="bt-profile-status" class="muted" style="font-size:12px" aria-live="polite">La génération distante nécessite un fournisseur configuré sur le serveur.</p></div></section>`;
    document.body.appendChild(sheet);
    const close=()=>sheet.classList.remove("open");
    trigger.onclick=()=>sheet.classList.add("open");
    $("#bt-profile-close").onclick=close;
    sheet.addEventListener("click",e=>{if(e.target===sheet)close()});
    $("#bt-open-settings").onclick=()=>{const p=$("#bt-settings-panel");p.hidden=!p.hidden;$("#bt-profile-api").value=localStorage.getItem("blizztoon.apiBaseUrl")||"";};
    $("#bt-open-manual").onclick=()=>{window.location.href="./manual.html"};
    $("#bt-profile-save").onclick=()=>{const v=$("#bt-profile-api").value.trim().replace(/\/$/,"");if(v&&!/^https:\/\//i.test(v)){if(window.toast)window.toast("Utilise une adresse HTTPS valide.");else alert("Utilise une adresse HTTPS valide.");return;}localStorage.setItem("blizztoon.apiBaseUrl",v);if(window.toast)window.toast("Adresse du serveur enregistrée.");else alert("Adresse du serveur enregistrée.");};
    $("#bt-profile-test").onclick=async()=>{const base=$("#bt-profile-api").value.trim().replace(/\/$/,"");const status=$("#bt-profile-status");if(!base||!/^https:\/\//i.test(base)){status.textContent="Entre une adresse HTTPS valide.";return;}status.textContent="Test de connexion…";try{const response=await fetch(base+"/api/health",{headers:{Accept:"application/json"}});const data=await response.json();if(!response.ok)throw new Error(data.error||"Réponse serveur invalide.");status.textContent="Serveur accessible · Texte IA : "+(data.storyConfigured?"configuré":"non configuré")+" · Images IA : "+(data.imageConfigured?"configurées":"non configurées")+". Aucun secret n’est affiché.";}catch(error){status.textContent="Connexion impossible : "+String(error.message||error)+".";}};
  }
  if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",mount);else mount();
})();