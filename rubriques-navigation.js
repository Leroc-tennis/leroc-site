// Navigation illustrée entre les rubriques LEROC
(function(){
 const groups={
  club:[
   ["Historique","historique.html","images/Couchersoleil.JPG"],
   ["Installations","installations.html","images/Nuit terrain.jpg"],
   ["Administration du club","administration-club.html","images/Bâche leroc.png"],
   ["Enseignants","enseignants-dirigeants.html","images/Terre battue.jpg"]
  ],
  competitions:[
   ["Équipes jeunes","equipes-jeunes.html","images/Supporters.JPG"],
   ["Équipes adultes","equipes-adultes.html","images/Doubleun.JPG"],
   ["Tournois","tournois.html","images/Lerocenfinale.JPG"],
   ["Classements","classements.html","images/NTCofficielle.jpeg"]
  ],
  plus:[
   ["Boutique","boutique.html","images/Casquette.jpg"],
   ["École de tennis","galaxie-tennis.html","images/Chocolatnoel.JPG"],
   ["Actu du tennis Pro","actu-tennis.html","images/Doubleun.JPG"],
   ["Galerie photos","galerie-photos.html","images/Repasexter.JPG"],
   ["Documents utiles","documents-utiles.html","images/Repastables.JPG"],
   ["Liens utiles","liens-utiles.html","images/Courtdeux.jpg"]
  ]
 };
 const current=location.pathname.split("/").pop();
 let group=null;
 for(const items of Object.values(groups)){
  if(items.some(item=>item[1]===current)){group=items;break;}
 }
 if(!group)return;
 if(current==="actu-tennis.html")return;
 const fourCardPages=["liens-utiles.html","galaxie-tennis.html","boutique.html","galerie-photos.html","documents-utiles.html"];
 const relatedByPage={
  "liens-utiles.html":[
   ["Boutique","boutique.html","images/Casquette.jpg?v=20261229"],
   ["Documents utiles","documents-utiles.html","images/Repastables.JPG"],
   ["Galerie photos","galerie-photos.html","images/Repasexter.JPG"],
   ["École de tennis","galaxie-tennis.html","images/Chocolatnoel.JPG"]
  ],
  "galaxie-tennis.html":[
   ["Boutique","boutique.html","images/Casquette.jpg?v=20261229"],
   ["Actu du tennis Pro","actu-tennis.html","images/Doubleun.JPG"],
   ["Galerie photos","galerie-photos.html","images/Repasexter.JPG"],
   ["Documents utiles","documents-utiles.html","images/Repastables.JPG"]
  ],
  "boutique.html":[
   ["École de tennis","galaxie-tennis.html","images/Chocolatnoel.JPG"],
   ["Documents utiles","documents-utiles.html","images/Repastables.JPG"],
   ["Galerie photos","galerie-photos.html","images/Repasexter.JPG"],
   ["Liens utiles","liens-utiles.html","images/Courtdeux.jpg"]
  ],
  "galerie-photos.html":[
   ["Boutique","boutique.html","images/Casquette.jpg?v=20261229"],
   ["Documents utiles","documents-utiles.html","images/Repastables.JPG"],
   ["École de tennis","galaxie-tennis.html","images/Chocolatnoel.JPG"],
   ["Liens utiles","liens-utiles.html","images/Courtdeux.jpg"]
  ],
  "documents-utiles.html":[
   ["Boutique","boutique.html","images/Casquette.jpg?v=20261229"],
   ["École de tennis","galaxie-tennis.html","images/Chocolatnoel.JPG"],
   ["Liens utiles","liens-utiles.html","images/Courtdeux.jpg"],
   ["Galerie photos","galerie-photos.html","images/Repasexter.JPG"]
  ]
 };
 const relatedItems=relatedByPage[current]||group.filter(item=>item[1]!==current).slice(0,3);
 const section=document.createElement("section");
 section.className="related-hub content-section"+(fourCardPages.includes(current)?" related-hub-plus-four":"");
 const heading=document.createElement("div");
 heading.className="section-heading";
 const grid=document.createElement("div");
 grid.className="hub-grid";
 relatedItems.forEach(item=>{
  const link=document.createElement("a");
  link.className="hub-card hub-card-title-only";
  link.href=item[1];
  link.style.setProperty("--hub-image",'url("'+item[2]+'")');
  const title=document.createElement("span");
  title.className="hub-card-title";
  title.textContent=item[0];
  link.appendChild(title);
  grid.appendChild(link);
 });
 section.append(heading,grid);
 const main=document.querySelector("main");
 if(main)main.appendChild(section);
})();