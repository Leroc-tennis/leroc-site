// Navigation illustrée entre les rubriques LEROC
(function(){
 const groups={
  club:[
   ["Historique","historique.html","images/Couchersoleil.JPG","Les grandes étapes de la vie du club."],
   ["Installations","installations.html","images/Courtdeux.jpg","Deux communes, six courts et un club-house."],
   ["Administration du club","administration-club.html","images/Repasmonde.JPG","Le bureau, les commissions et l’organisation."],
   ["Enseignants","enseignants-dirigeants.html","images/Publiczen.JPG","Les enseignants et les bénévoles du LEROC."]
  ],
  competitions:[
   ["Équipes jeunes","equipes-jeunes.html","images/Supporters.JPG","Les jeunes du LEROC en compétition."],
   ["Équipes adultes","equipes-adultes.html","images/Doubleun.JPG","Les équipes adultes et leurs rencontres."],
   ["Tournois","tournois.html","images/Lerocenfinale.JPG","Les rendez-vous sportifs du club."],
   ["Classements","classements.html","images/NTCofficielle.jpeg","Suivre les classements des joueurs."]
  ],
  plus:[
   ["Boutique","boutique.html","images/Logoleroc.JPG","Les articles aux couleurs du club."],
   ["École de tennis","galaxie-tennis.html","images/Chocolatnoel.JPG","L’apprentissage et la progression des jeunes."],
   ["L’actu pro du tennis","actu-tennis.html","images/Doubleun.JPG","Les dernières nouvelles du tennis."],
   ["Galerie photos","galerie-photos.html","images/Repasexter.JPG","Les images de la vie du LEROC."],
   ["Documents utiles","documents-utiles.html","images/Repastables.JPG","Les documents pratiques du club."],
   ["Liens utiles","liens-utiles.html","images/Courtdeux.jpg","Les sites et services utiles."]
  ]
 };
 const current=location.pathname.split("/").pop();
 let group=null;
 for(const [key,items] of Object.entries(groups)){if(items.some(x=>x[1]===current)){group=items;break;}}
 if(!group)return;
 const relatedItems=group.filter(x=>x[1]!==current).slice(0,3);
 const section=document.createElement("section");
 section.className="related-hub content-section";
 section.innerHTML='<div class="section-heading"><p class="eyebrow">À découvrir également</p><h2>En savoir plus +</h2></div><div class="hub-grid">'+relatedItems.map((x,i)=>'<a class="hub-card" href="'+x[1]+'" style="--hub-image:url(\''+x[2]+'\')"><span class="hub-card-kicker">LEROC · '+String(i+1).padStart(2,"0")+'</span><span class="hub-card-title">'+x[0]+'</span><span class="hub-card-desc">'+x[3]+'</span><span class="hub-card-more">En savoir plus +</span></a>').join("")+'</div>';
 const main=document.querySelector("main");
 if(main)main.appendChild(section);
})();