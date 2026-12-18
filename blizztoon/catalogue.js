/* BLIZZTOON DISCOVERY CATALOGUE · 30 original completed short-form series */
(()=>{"use strict";
const stories=[
["After the Last Bell","Romance","Une élève et un musicien échangent des lettres anonymes sans savoir qu'ils se connaissent déjà.","Mina","Jae","Ils se reconnaissent enfin lors du concert de fin d'année et choisissent de continuer à s'écrire, cette fois sans se cacher.","#f4b7c9","#6c3b62"],
["Crown of Ashes","Fantasy","Une apprentie cartographe découvre que les cartes de son royaume effacent les villes condamnées.","Elara","Kael","Elle détruit la carte royale et rend aux habitants le pouvoir de choisir leur avenir.","#b86c4d","#30233f"],
["Neon Requiem","Science-fiction","Dans une mégalopole où les souvenirs sont archivés, un coursier livre un souvenir interdit.","Ren","Iris","Le souvenir révèle l'histoire effacée de la ville et devient la mémoire commune de ses habitants.","#43c4c4","#26325e"],
["The Silent Witness","Mystère","Une jeune archiviste entend les secrets enfermés dans les objets d'un musée.","Sena","Do-yun","Elle expose le mensonge derrière la disparition d'une œuvre et rend son nom à son créateur.","#73869c","#27354a"],
["Goal Line Hearts","Sports","Deux rivaux du lycée doivent former un duo pour sauver leur club de football.","Haru","Min-jae","Ils remportent le tournoi régional et comprennent que leur rivalité les a fait grandir ensemble.","#e7a45b","#354d6b"],
["Café Between Worlds","Slice of Life","Un café n'ouvre qu'aux personnes qui ont besoin d'une seconde chance.","Nari","Sol","La propriétaire transmet le café à ses habitués, qui en font un refuge pour tout le quartier.","#bc8b66","#65465b"],
["Moonlit Pact","Fantasy","Une gardienne de lune conclut un pacte avec le dernier esprit d'une forêt oubliée.","Ayla","Eren","Le pacte est rompu sans violence et la forêt renaît grâce aux villages réunis.","#6676bd","#27304e"],
["Room 404","Thriller","Des étudiants reçoivent des messages d'une salle qui n'existe sur aucun plan.","Yun","Hana","Ils découvrent une expérience abandonnée et rendent publiques les preuves avant de fermer la salle.","#7d8b9e","#232a3d"],
["The Last Encore","Musique","Une chanteuse perd sa voix avant l'audition qui devait changer sa vie.","Lia","Jun","Elle retrouve sa voie en composant avec son groupe une chanson que chacun peut porter.","#c36a8f","#3b2b55"],
["Paper Planets","Aventure","Deux enfants construisent des planètes miniatures pour retrouver un message de leur grand-père.","Noa","Milo","Le dernier message leur apprend que l'aventure était une invitation à rester curieux.","#e3a96e","#4d5d86"],
["Contract of Roses","Romance","Deux héritiers signent un faux contrat pour protéger leurs familles d'une fusion hostile.","Soo-ah","Ian","Ils annulent le contrat et choisissent librement leur avenir, ensemble ou séparément.","#df9aaa","#754d65"],
["Iron Orchard","Science-fiction","Une mécanicienne réveille des robots jardiniers dans une station spatiale désertée.","Tara","Unit-7","La station devient un jardin habité où humains et machines reconstruisent leur foyer.","#8cae85","#304f5c"],
["Blue Hour Detective","Mystère","Un photographe remarque un détail identique dans des clichés pris à vingt ans d'écart.","Ji-ho","Ara","La série de photos permet de retrouver l'histoire d'un quartier et de réunir ses anciens voisins.","#5e9ebc","#29365d"],
["Dungeon Delivery","Fantasy","Un livreur doit traverser un donjon pour remettre un colis dont personne ne connaît le destinataire.","Finn","Rumi","Le colis contient les graines qui restaurent le village du fond du donjon.","#b48a58","#48314c"],
["Zero Gravity Club","Comédie","Un club scolaire de sciences tente de construire une salle de gravité zéro avec un budget minuscule.","Maki","Theo","Leur invention ratée devient une attraction scientifique qui sauve le club.","#73b8c2","#3b4775"],
["Winter Letters","Drame","Une bibliothécaire trie des lettres jamais envoyées dans une ville enneigée.","Yeri","Dae","Les lettres sont rendues à leurs destinataires et deux familles se réconcilient.","#a7c6d8","#58617f"],
["Wild Circuit","Action","Une pilote participe à une course de drones pour sauver l'atelier de son quartier.","Kira","Zed","Elle gagne en équipe et transforme la compétition en atelier ouvert aux jeunes pilotes.","#d07b57","#35465f"],
["The Glass Garden","Romance","Une botaniste et un architecte restaurent une serre abandonnée avant sa démolition.","Hye","Leon","La serre devient un jardin public et leur relation trouve un nouveau départ.","#8dbb9c","#3e665f"],
["Mythos Academy","Fantasy","Un nouvel élève découvre que les mythes étudiés en classe sont des souvenirs vivants.","Ari","Selene","Les élèves réécrivent la dernière page du mythe et libèrent leur école de sa boucle.","#8d7fc4","#35365d"],
["Offline Hearts","Romance","Deux créateurs de contenu décident de vivre une semaine sans réseaux sociaux.","Dami","Eun","Ils terminent leur défi avec une amitié réelle et une idée de projet commun.","#e5a3b2","#684a73"],
["Red Signal","Thriller","Une opératrice radio capte chaque nuit un signal qui annonce des pannes avant qu'elles arrivent.","Mira","Joon","Elle découvre une boucle de maintenance et aide la ville à réparer son réseau.","#c75e5b","#402d48"],
["Little Big Kitchen","Comédie","Une équipe d'élèves transforme une cantine vide en restaurant communautaire.","Bomi","Alex","Le restaurant gagne le concours local et reste ouvert grâce aux habitants.","#e4ad70","#74513f"],
["Starbound Promise","Aventure","Deux apprentis astronautes cherchent la balise d'un vaisseau disparu.","Lune","Orion","Ils retrouvent l'équipage et choisissent de guider la prochaine mission de secours.","#8198d5","#30395f"],
["Shadow Library","Mystère","Une lectrice trouve un livre qui change de fin selon la personne qui le lit.","Eun","Ryo","Elle écrit une fin collective qui permet à chacun de garder son propre souvenir.","#83779f","#302a42"],
["Mecha Bloom","Science-fiction","Une pilote répare un mécha agricole pour sauver les récoltes d'une colonie.","Nika","B-12","Le mécha devient un outil partagé et la colonie retrouve son autonomie.","#83ad91","#344f63"],
["The Royal Substitute","Comédie","Une pâtissière doit remplacer une princesse pendant une cérémonie diplomatique.","Lotti","Prince Ren","La cérémonie réussit grâce à son honnêteté et la princesse reprend sa place sans masque.","#d9a66d","#63445d"],
["Beyond the Bridge","Drame","Deux amis d'enfance se retrouvent pour restaurer le pont qui reliait leurs villages.","Amin","Sora","Le pont est rouvert et chacun ose enfin poursuivre le rêve qu'il avait abandonné.","#8bb6c7","#41506b"],
["Spellcheck","Fantasy","Une apprentie sorcière découvre que les fautes dans son grimoire créent de nouveaux sorts.","Pia","Nox","Elle transforme son grimoire imparfait en manuel collaboratif pour les apprentis.","#aa8ac9","#403454"],
["Sunday Rivals","Sports","Deux équipes de quartier fusionnent après la fermeture de leur terrain.","Yuto","Chris","Le nouveau club remporte son premier match et garde les deux identités vivantes.","#d39c64","#394e70"],
["A Thousand Small Suns","Slice of Life","Une jeune peintre dessine chaque jour une personne qui a illuminé son quartier.","Mina","Eli","Son exposition rassemble les habitants et révèle que chacun a été la lumière d'un autre.","#e6a77f","#70506a"]
];
const palette=["#f0a9bb","#91b5c7","#b39acb","#d5a16e","#8cb7a0","#d08d85"];
function esc(s){return String(s).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]))}
const all=stories.map((s,i)=>({id:"catalogue-"+i,title:s[0],genre:s[1],synopsis:s[2],cast:[{name:s[3],role:"Protagoniste"},{name:s[4],role:"Personnage clé"}],ending:s[5],colors:[s[6],s[7]],completed:true,chapters:[
{title:"Le premier pas",summary:s[2],panels:[["Ouverture",s[2]],["Rencontre",s[3]+" découvre que sa journée ne sera pas ordinaire."],["Un doute",s[4]+" apparaît avec une question que personne n'osait poser."],["Le choix",s[3]+" : « Je ne vais pas détourner le regard. »"],["À suivre", "Le premier pas est fait. Reste à découvrir ce qu'il va changer."]]},
{title:"Le tournant",summary:"Les deux personnages affrontent ensemble le cœur du problème.",panels:[["Obstacle","Le plan semble impossible et le temps manque."],["Confiance",s[4]+" : « Tu n'as pas à porter tout ça seul."],["Révélation","Un détail oublié change leur compréhension de la situation."],["Décision",s[3]+" choisit d'avancer avec courage et lucidité."],["Dernière épreuve","Le moment décisif approche. Ils savent enfin ce qu'ils risquent."]]},
{title:"Une nouvelle lumière",summary:s[5],panels:[["Climax","Tout ce qu'ils ont appris les conduit à leur dernière décision."],["Réponse",s[4]+" : « Cette fois, on choisit notre propre chemin. »"],["Résolution",s[5]],["Épilogue","Le quotidien reprend, différent parce qu'ils ont changé."],["FIN","Une histoire complète. Merci d'avoir lu."]]}
]}));
let activeGenre="Tous",query="";
function card(s,i){return '<article class="card bt-card"><div class="cover bt-cover" style="--c1:'+s.colors[0]+';--c2:'+s.colors[1]+'"><strong>'+esc(s.title)+'</strong></div><div class="cardbody bt-cardbody"><h3>'+esc(s.title)+'</h3><div class="bt-genre">'+esc(s.genre)+' · '+s.chapters.length+' chapitres · Terminée</div><button type="button" data-open-story="'+i+'">Lire maintenant</button></div></article>'}
function mount(){
 const home=document.querySelector("#home");if(!home)return;
 const hero=home.querySelector(".hero");
 hero.insertAdjacentHTML("afterend",'<div class="bt-homebar"><input id="bt-search" type="search" placeholder="Rechercher un titre, un genre..."></div><div class="bt-tabs" id="bt-genres"></div><div class="bt-hero"><small>BLIZZTOON ORIGINALS · COLLECTION</small><h2>Ton prochain univers commence ici.</h2><p>30 séries originales courtes, avec un début, un développement et une vraie conclusion.</p></div>');
 const old=home.querySelector(".section");old.innerHTML='<div class="sectionhead"><h2 id="bt-list-title">Toutes les séries</h2><span class="muted">30 titres</span></div><div class="grid" id="bt-catalogue"></div>';
 const genres=["Tous",...new Set(all.map(x=>x.genre))];
 const tabs=document.querySelector("#bt-genres");
 tabs.innerHTML=genres.map(g=>'<button type="button" data-genre="'+esc(g)+'">'+esc(g)+'</button>').join("");
 function draw(){const filtered=all.map((s,i)=>({...s,index:i})).filter(s=>(activeGenre==="Tous"||s.genre===activeGenre)&&(!query||(s.title+" "+s.genre+" "+s.synopsis).toLowerCase().includes(query)));document.querySelector("#bt-list-title").textContent=activeGenre==="Tous"?"Toutes les séries":activeGenre;document.querySelector("#bt-catalogue").innerHTML=filtered.map(s=>card(s,s.index)).join("")||'<p>Aucun résultat.</p>';tabs.querySelectorAll("button").forEach(b=>b.classList.toggle("active",b.dataset.genre===activeGenre));}
 tabs.addEventListener("click",e=>{const b=e.target.closest("[data-genre]");if(!b)return;activeGenre=b.dataset.genre;draw()});
 document.querySelector("#bt-search").addEventListener("input",e=>{query=e.target.value.toLowerCase();draw()});
 document.querySelector("#bt-catalogue").addEventListener("click",e=>{const b=e.target.closest("[data-open-story]");if(b)openStory(Number(b.dataset.openStory))});
 document.querySelectorAll("[data-go='studio']").forEach(b=>b.textContent="✦ Créer une histoire");
 draw();
}
function openStory(index){
 const s=all[index];if(!s)return;let ch=0;
 document.querySelectorAll(".page").forEach(p=>p.classList.toggle("active",p.id==="reader"));
 document.querySelectorAll("[data-page]").forEach(p=>p.classList.toggle("active",p.dataset.page==="reader"));
 const root=document.querySelector("#readercontent");root.className="bt-reader";root.innerHTML='<div class="bt-readerhead"><button id="bt-back">‹ Découvrir</button><b>BLIZZTOON</b><span style="color:#00a979;font-size:11px;font-weight:700">TERMINÉE</span></div><div class="bt-reading"><div class="bt-cover" style="margin:16px;height:190px;aspect-ratio:auto;--c1:'+s.colors[0]+';--c2:'+s.colors[1]+'"><strong style="font-size:26px">'+esc(s.title)+'</strong></div><h1>'+esc(s.title)+'</h1><p class="bt-desc">'+esc(s.synopsis)+'<br><b>'+esc(s.genre)+' · Série complète · 3 chapitres</b></p><div id="bt-chapter"></div><div class="bt-readerfoot"><button id="bt-prev">← Précédent</button><button id="bt-next">Chapitre suivant →</button></div></div>';
 function draw(){const c=s.chapters[ch];document.querySelector("#bt-chapter").innerHTML='<div class="bt-chapter">CHAPITRE '+(ch+1)+' · '+esc(c.title)+'</div>'+c.panels.map((p,i)=>'<div class="bt-panel" style="--p1:'+s.colors[0]+';--p2:'+s.colors[1]+'"><span class="bt-shot">CASE '+(i+1)+' · '+esc(p[0])+'</span><p>'+esc(p[1])+'</p></div>').join("")+(ch===2?'<div class="bt-chapter" style="text-align:center;color:#00a979">FIN DE LA SÉRIE · '+esc(s.ending)+'</div>':'');document.querySelector("#bt-prev").disabled=ch===0;document.querySelector("#bt-next").textContent=ch===2?"Retour à la découverte":"Chapitre suivant →";}
 document.querySelector("#bt-back").onclick=()=>{document.querySelectorAll(".page").forEach(p=>p.classList.toggle("active",p.id==="home"));window.scrollTo(0,0)};
 document.querySelector("#bt-prev").onclick=()=>{if(ch>0){ch--;draw();window.scrollTo(0,0)}};
 document.querySelector("#bt-next").onclick=()=>{if(ch<2){ch++;draw();window.scrollTo(0,0)}else{document.querySelector("#bt-back").click()}};
 draw();window.scrollTo(0,0);
}
if(document.readyState==="loading")document.addEventListener("DOMContentLoaded",mount);else mount();
})();