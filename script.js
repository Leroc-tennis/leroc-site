// Navigation principale commune du LEROC
(function () {
  const header = document.querySelector('.site-header');
  const nav = document.querySelector('#main-nav');
  if (!header || !nav) return;
  const groups = [
    { label: 'Le club', href: 'le-club.html', items: [
      ['Historique', 'historique.html'],
      ['Installations', 'installations.html'],
      ['Administration du club', 'administration-club.html'],
      ['Enseignants', 'enseignants-dirigeants.html']
    ]},
    { label: 'Compétitions', href: 'competitions.html', items: [
      ['Équipes jeunes', 'equipes-jeunes.html'],
      ['Équipes adultes', 'equipes-adultes.html'],
      ['Tournois', 'tournois.html'],
      ['Classements', 'classements.html']
    ]},
    { label: 'Actualités', href: 'actualites.html' },
    { label: 'Partenaires', href: 'partenaires.html' },
    { label: 'Plus', href: 'plus.html', items: [
      ['Boutique', 'boutique.html'],
      ['École de tennis', 'galaxie-tennis.html'],
      ['Actu du tennis Pro', 'actu-tennis.html'],
      ['Galerie photos', 'galerie-photos.html'],
      ['Documents utiles', 'documents-utiles.html'],
      ['Liens utiles', 'liens-utiles.html'],
      ['Administrateurs', 'administration-adherents.html']
    ]}
  ];
  const current = window.location.pathname.split('/').pop() || 'index.html';
  const home = header.querySelector('.brand');
  if (home) {
    home.href = 'index.html';
    home.setAttribute('aria-label', 'Accueil LEROC');
    home.innerHTML = '<img class="brand-mark" src="images/Logoleroc.JPG?v=4" alt=""><span class="brand-identity"><strong>LEROC</strong><small>Lesperon Raquette Onesse Club</small></span>';
  }
  nav.innerHTML = groups.map(group => {
    if (group.items) {
      const active = group.href === current || group.items.some(item => item[1] === current);
      return '<div class="nav-dropdown' + (active ? ' active' : '') + '"><a class="nav-dropdown-toggle" href="' + group.href + '">' + group.label + '<span aria-hidden="true">⌄</span></a><div class="nav-dropdown-menu">' + group.items.map(item => '<a href="' + item[1] + '"' + (item[1] === current ? ' aria-current="page"' : '') + '>' + item[0] + '</a>').join('') + '</div></div>';
    }
    return '<a class="nav-link" href="' + group.href + '">' + group.label + '</a>';
  }).join('');
  const sub = document.createElement('div');
  sub.className = 'site-subnav';
  sub.innerHTML = '<a href="contacter-club.html">Contact</a><a class="subnav-member" href="espace-adherents.html">Espace adhérents</a>';
  header.appendChild(sub);
  // Menus déroulants : fermeture différée pour laisser le temps de rejoindre le sous-menu.
  nav.querySelectorAll('.nav-dropdown').forEach(dropdown => {
    let closeTimer = null;
    const button = dropdown.querySelector('.nav-dropdown-toggle');
    const openMenu = () => {
      if (closeTimer) window.clearTimeout(closeTimer);
      dropdown.classList.add('open');
      if (button) button.setAttribute('aria-expanded', 'true');
    };
    const scheduleClose = () => {
      if (closeTimer) window.clearTimeout(closeTimer);
      closeTimer = window.setTimeout(() => {
        dropdown.classList.remove('open');
        if (button) button.setAttribute('aria-expanded', 'false');
      }, 650);
    };
    dropdown.addEventListener('mouseenter', openMenu);
    dropdown.addEventListener('mouseleave', scheduleClose);
    dropdown.addEventListener('focusin', openMenu);
    dropdown.addEventListener('focusout', event => {
      if (!dropdown.contains(event.relatedTarget)) scheduleClose();
    });

  });
  document.addEventListener('click', event => {
    if (!nav.contains(event.target)) nav.querySelectorAll('.nav-dropdown.open').forEach(dropdown => {
      dropdown.classList.remove('open');
      const button = dropdown.querySelector('.nav-dropdown-toggle');
      if (button) button.setAttribute('aria-expanded', 'false');
    });
  });
  const toggle = header.querySelector('.menu-toggle');
  if (toggle) {
    toggle.addEventListener('click', () => {
      const isOpen = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', String(isOpen));
    });
    nav.addEventListener('click', event => {
      if (event.target.closest('a')) { nav.classList.remove('open'); toggle.setAttribute('aria-expanded', 'false'); }
    });
  }
})();

// Authentification de l'espace adhérents LEROC
const signupForm = document.querySelector('#signup-form');
const loginForm = document.querySelector('#login-form');

if (signupForm && loginForm) {
  const signupMessage = document.querySelector('#signup-message');
  const loginMessage = document.querySelector('#login-message');
  const logoutButton = document.querySelector('#logout-button');
  const resetRequestForm = document.querySelector('#reset-request-form');
  const newPasswordForm = document.querySelector('#new-password-form');
  const passwordMessage = document.querySelector('#password-message');
  // Une session de récupération ne doit pas être traitée comme une connexion ordinaire.
  let passwordRecoveryInProgress = /(?:[?&#])type=recovery(?:&|$)/.test(window.location.search + window.location.hash);

  if (!window.supabase || !window.LEROC_SUPABASE_URL || !window.LEROC_SUPABASE_PUBLISHABLE_KEY) {
    signupMessage.textContent = "Le service d'inscription n'est pas disponible pour le moment. Merci de réessayer plus tard.";
    loginMessage.textContent = "Le service de connexion n'est pas disponible pour le moment.";
  } else {
    const client = window.LEROC_SUPABASE_CLIENT;

    const showProfileStatus = async (user) => {
      const { data: profile, error } = await client
        .from('profiles')
        .select('first_name,last_name,status,role')
        .eq('id', user.id)
        .single();

      if (error || !profile) {
        await client.auth.signOut();
        loginMessage.textContent = "Impossible de vérifier votre autorisation. Contactez un responsable du club.";
        logoutButton.hidden = true;
        return;
      }

      if (profile.status !== 'approved') {
        await client.auth.signOut();
        const messages = {
          pending: "Votre adresse e-mail est confirmée, mais votre demande est encore en attente de validation par un responsable du LEROC.",
          rejected: "Votre demande de compte a été refusée par un responsable du LEROC. Vous pouvez contacter le club pour obtenir des informations.",
          disabled: "Votre compte a été désactivé par un responsable du LEROC. Vous ne pouvez plus accéder aux espaces réservés. Contactez le club si vous pensez qu’il s’agit d’une erreur."
        };
        loginMessage.textContent = messages[profile.status] || "Votre compte n'est pas encore autorisé à accéder à cet espace.";
        logoutButton.hidden = true;
        return;
      }

      loginMessage.textContent = "Bonjour " + (profile.first_name || "") + " ! Votre compte est validé. Les rubriques réservées seront accessibles depuis votre espace.";
      logoutButton.hidden = false;
    };

    client.auth.onAuthStateChange((event) => {
      if (event === 'PASSWORD_RECOVERY') {
        passwordRecoveryInProgress = true;
        newPasswordForm.hidden = false;
        resetRequestForm.hidden = true;
        passwordMessage.textContent = "Choisissez votre nouveau mot de passe.";
      }
    });

    resetRequestForm.addEventListener('submit', async (event) => {
      event.preventDefault();
      passwordMessage.textContent = "";
      const email = String(new FormData(resetRequestForm).get('email') || '').trim();
      const submit = resetRequestForm.querySelector('button[type="submit"]');
      submit.disabled = true;
      submit.textContent = "Envoi en cours…";
      const { error } = await client.auth.resetPasswordForEmail(email, {
        redirectTo: "https://leroc-tennis.github.io/leroc-site/espace-adherents.html"
      });
      submit.disabled = false;
      submit.textContent = "Recevoir un lien de réinitialisation";
      passwordMessage.textContent = error
        ? "Impossible d'envoyer le lien : " + error.message
        : "Si cette adresse correspond à un compte, un e-mail de réinitialisation vient d'être envoyé. Consultez votre boîte de réception.";
    });

    newPasswordForm.addEventListener('submit', async (event) => {
      event.preventDefault();
      const form = new FormData(newPasswordForm);
      const password = String(form.get('password') || '');
      const confirmation = String(form.get('password_confirm') || '');
      if (password.length < 8 || password !== confirmation) {
        passwordMessage.textContent = password !== confirmation
          ? "Les deux mots de passe ne correspondent pas."
          : "Le mot de passe doit contenir au moins 8 caractères.";
        return;
      }
      const { data: sessionData, error: sessionError } = await client.auth.getSession();
      if (sessionError || !sessionData.session) {
        passwordMessage.textContent = "Le lien de réinitialisation a été ouvert, mais la session temporaire n'est pas disponible. Demandez un nouveau lien et ouvrez-le directement dans Safari, sans copier-coller l'adresse.";
        return;
      }
      const submit = newPasswordForm.querySelector('button[type="submit"]');
      submit.disabled = true;
      submit.textContent = "Enregistrement…";
      const { error } = await client.auth.updateUser({ password });
      submit.disabled = false;
      submit.textContent = "Enregistrer le nouveau mot de passe";
      passwordMessage.textContent = error
        ? "La modification a échoué : " + error.message
        : "Votre mot de passe a été modifié. Vous pouvez maintenant vous connecter.";
      if (!error) {
        newPasswordForm.reset();
        newPasswordForm.hidden = true;
        resetRequestForm.hidden = false;
      }
    });

    signupForm.addEventListener('submit', async (event) => {
      event.preventDefault();
      signupMessage.textContent = "";
      const form = new FormData(signupForm);
      const firstName = String(form.get('first_name') || '').trim();
      const lastName = String(form.get('last_name') || '').trim();
      const email = String(form.get('email') || '').trim();
      const phone = String(form.get('phone') || '').trim();
      const password = String(form.get('password') || '');
      const confirmation = String(form.get('password_confirm') || '');
      const submit = signupForm.querySelector('button[type="submit"]');

      if (password !== confirmation) {
        signupMessage.textContent = "Les deux mots de passe ne correspondent pas.";
        return;
      }
      if (password.length < 8) {
        signupMessage.textContent = "Le mot de passe doit contenir au moins 8 caractères.";
        return;
      }

      submit.disabled = true;
      submit.textContent = "Envoi en cours…";
      const { data, error } = await client.auth.signUp({
        email,
        password,
        options: {
          data: { first_name: firstName, last_name: lastName, phone },
          emailRedirectTo: window.location.href.split('?')[0]
        }
      });
      submit.disabled = false;
      submit.textContent = "Envoyer ma demande";

      if (error) {
        signupMessage.textContent = error.message;
        return;
      }

      signupForm.reset();
      if (data.session) {
        signupMessage.textContent = "Votre demande a bien été envoyée. Votre compte doit maintenant être validé par un responsable du LEROC avant tout accès.";
      } else {
        signupMessage.textContent = "Votre demande a bien été enregistrée. Consultez votre boîte e-mail pour confirmer votre adresse. Un responsable du LEROC devra ensuite valider votre compte avant tout accès.";
      }
    });

    loginForm.addEventListener('submit', async (event) => {
      event.preventDefault();
      loginMessage.textContent = "";
      const form = new FormData(loginForm);
      const email = String(form.get('email') || '').trim();
      const password = String(form.get('password') || '');
      const submit = loginForm.querySelector('button[type="submit"]');
      submit.disabled = true;
      submit.textContent = "Connexion…";

      const { data, error } = await client.auth.signInWithPassword({ email, password });
      submit.disabled = false;
      submit.textContent = "Me connecter";

      if (error) {
        loginMessage.textContent = error.code === "email_not_confirmed"
          ? "Votre adresse e-mail n’a pas encore été confirmée. Consultez le message envoyé par Supabase."
          : error.code === "user_banned"
            ? "Ce compte a été désactivé. Contactez un responsable du LEROC."
            : "Connexion impossible : vérifiez votre adresse e-mail et votre mot de passe. Si votre compte a été désactivé, le message correspondant s’affichera après une connexion réussie.";
        return;
      }
      await showProfileStatus(data.user);
    });

    logoutButton.addEventListener('click', async () => {
      const { error } = await client.auth.signOut();
      logoutButton.hidden = true;
      loginMessage.textContent = error ? "La déconnexion n'a pas abouti. Réessayez." : "Vous êtes déconnecté.";
    });

    client.auth.getSession().then(({ data }) => {
      // Ne pas appeler showProfileStatus pendant une récupération : cette fonction
      // déconnecte volontairement les comptes en attente de validation.
      if (data.session && !passwordRecoveryInProgress) showProfileStatus(data.session.user);
    });
  }
}


// Statistiques de fréquentation LEROC — comptage anonyme, sans adresse IP.
(function () {
  if (!window.supabase || !window.LEROC_SUPABASE_URL || !window.LEROC_SUPABASE_PUBLISHABLE_KEY) return;
  try {
    const client = window.LEROC_SUPABASE_CLIENT;
    const storageKey = 'leroc_analytics_visit';
    const now = Date.now();
    let visit = null;
    try { visit = JSON.parse(sessionStorage.getItem(storageKey) || 'null'); } catch (_) {}
    if (!visit || !visit.id || !visit.lastSeen || now - visit.lastSeen > 30 * 60 * 1000) {
      const id = (window.crypto && crypto.randomUUID)
        ? crypto.randomUUID()
        : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, c => {
            const r = Math.random() * 16 | 0;
            return (c === 'x' ? r : (r & 3 | 8)).toString(16);
          });
      visit = { id, lastSeen: now };
    } else {
      visit.lastSeen = now;
    }
    sessionStorage.setItem(storageKey, JSON.stringify(visit));
    const path = window.location.pathname.split('/').pop() || 'index.html';
    client.rpc('record_leroc_page_view', { p_visit_id: visit.id, p_page_path: path })
      .then(({ error }) => { if (error) console.warn('Statistiques LEROC non enregistrées.'); });
  } catch (error) {
    console.warn('Suivi statistique LEROC indisponible.');
  }
})();


// Agrandissement des photos du site : le cadre reste ouvert jusqu'au prochain clic.
(function () {
  let viewer = null;
  let enlargedImage = null;

  function closeViewer() {
    if (!viewer) return;
    viewer.remove();
    viewer = null;
    enlargedImage = null;
  }

  function openViewer(img) {
    viewer = document.createElement('div');
    viewer.className = 'leroc-photo-viewer';
    viewer.setAttribute('role', 'dialog');
    viewer.setAttribute('aria-modal', 'true');
    viewer.setAttribute('aria-label', 'Photo agrandie');

    const frame = document.createElement('div');
    frame.className = 'leroc-photo-viewer-frame';
    enlargedImage = document.createElement('img');
    enlargedImage.src = img.currentSrc || img.src;
    enlargedImage.alt = img.alt || 'Photo du LEROC agrandie';
    frame.appendChild(enlargedImage);
    viewer.appendChild(frame);
    document.body.appendChild(viewer);
  }

  document.addEventListener('click', function (event) {
    // Les liens Ten'Up doivent toujours fonctionner, même si une photo est agrandie.
    const tenupLink = event.target.closest && event.target.closest('a[href*="tenup.fft.fr"]');
    if (tenupLink) {
      if (viewer) closeViewer();
      return;
    }

    if (viewer) {
      // Le prochain clic, où qu'il soit sur la page, referme le cadre.
      event.preventDefault();
      event.stopImmediatePropagation();
      closeViewer();
      return;
    }

    const img = event.target.closest && event.target.closest('img');
    if (!img || img.closest('.leroc-photo-viewer') || img.closest('.tenup-link') || img.closest('.partner-logo-link') || img.classList.contains('brand-mark')) return;
    if (!img.currentSrc && !img.src) return;

    event.preventDefault();
    event.stopImmediatePropagation();
    openViewer(img);
  }, true);
})();


// Pied de page commun à toutes les pages du LEROC.
(function () {
  const footer = document.querySelector('footer');
  if (!footer) return;
  footer.className = 'leroc-footer';
  footer.innerHTML = `
    <div class="leroc-footer-main">
      <section class="leroc-footer-column">
        <h2>PAGES</h2>
        <nav aria-label="Pages du site">
          <a href="le-club.html">Le club</a>
          <a href="competitions.html">Compétitions</a>
          <a href="actualites.html">Activités</a>
          <a href="partenaires.html">Partenaires</a>
          <a href="plus.html">Plus</a>
        </nav>
      </section>
      <section class="leroc-footer-column leroc-footer-follow">
        <h2>SUIVEZ-NOUS</h2>
        <div class="leroc-socials" aria-label="Réseaux sociaux du LEROC">
          <a href="https://www.facebook.com/LEROCOnesseLesperon" target="_blank" rel="noopener noreferrer" aria-label="Facebook LEROC">
            <svg class="leroc-social-icon leroc-facebook-icon" viewBox="0 0 32 32" aria-hidden="true"><circle cx="16" cy="16" r="16" fill="#0866ff"/><path fill="#fff" d="M18.1 27V17.4h3.2l.5-3.7h-3.7v-2.4c0-1.1.3-1.8 1.9-1.8H22V6.2c-.4-.1-1.6-.2-3-.2-3 0-5.1 1.8-5.1 5.2v2.5h-3.4v3.7h3.4V27z"/></svg>
            <span>Facebook</span>
          </a>
          <a href="https://www.instagram.com/leroconesselesperon/" target="_blank" rel="noopener noreferrer" aria-label="Instagram LEROC">
            <svg class="leroc-social-icon leroc-instagram-icon" viewBox="0 0 32 32" aria-hidden="true"><defs><linearGradient id="lerocInstagramGradient" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#ffdc80"/><stop offset=".35" stop-color="#f77737"/><stop offset=".68" stop-color="#e1306c"/><stop offset="1" stop-color="#833ab4"/></linearGradient></defs><rect x="2" y="2" width="28" height="28" rx="8" fill="url(#lerocInstagramGradient)"/><rect x="8" y="8" width="16" height="16" rx="5" fill="none" stroke="#fff" stroke-width="2.2"/><circle cx="16" cy="16" r="3.8" fill="none" stroke="#fff" stroke-width="2.2"/><circle cx="22" cy="10.5" r="1.4" fill="#fff"/></svg>
            <span>Instagram</span>
          </a>
        </div>
      </section>
      <section class="leroc-footer-column leroc-footer-address">
        <img class="leroc-footer-logo" src="images/Logoleroc.JPG?v=4" alt="Logo du LEROC">
        <p>284 route du Caillaou<br>40110 Onesse-Laharie</p>
      </section>
      <button class="leroc-footer-top" type="button" aria-label="Remonter en haut de la page" title="Remonter en haut">
        <svg viewBox="0 0 24 24" aria-hidden="true"><path d="m5 15 7-7 7 7"/></svg>
      </button>
    </div>
    <div class="leroc-footer-credit" style="margin:28px auto 0;padding-top:14px;border-top:1px solid rgba(255,255,255,.22);text-align:center;color:rgba(255,255,255,.88);font-size:13px;letter-spacing:.2px;">
      Site réalisé avec ❤️ par Jeff
    </div>`;
  const topButton = footer.querySelector('.leroc-footer-top');
  if (topButton) topButton.addEventListener('click', () => window.scrollTo({top:0,behavior:'smooth'}));
})();


/* Bandeaux photographiques thématiques pour les pages intérieures */
(function(){
  const path=(window.location.pathname.split('/').pop()||'index.html').toLowerCase();
  const themes={
    'le-club.html':'images/Couchersoleil.JPG',
    'competitions.html':'images/Supporters.JPG',
    'actualites.html':'images/Repasexter.JPG',
    'partenaires.html':'images/Repasmonde.JPG',
    'plus.html':'images/Publiczen.JPG',
    'historique.html':'images/Couchersoleil.JPG',
    'installations.html':'images/Courtdeux.jpg',
    'equipes-adultes.html':'images/Supporters.JPG',
    'equipes-jeunes.html':'images/Doubleun.JPG',
    'resultats.html':'images/Lerocenfinale.JPG',
    'tournois.html':'images/Courtdeux.jpg',
    'liens-utiles.html':'images/Courtdeux.jpg',
    'boutique.html':'images/Casquette.jpg?v=20261229',
    'documents-utiles.html':'images/Repastables.JPG',
    'galerie-photos.html':'images/Couchersoleil.JPG',
    'galaxie-tennis.html':'images/Chocolatnoel.JPG',
    'administration-club.html':'images/Repasmonde.JPG',
    'enseignants-dirigeants.html':'images/Publiczen.JPG',
    'contacter-club.html':'images/Repasexter.JPG',
    'espace-adherents.html':'images/Supporters.JPG'
  };
  const hero=document.querySelector('main > .page-hero');
  if(!hero||!themes[path]) return;
  hero.classList.add('themed-page-hero');
  hero.style.setProperty('background-image','url("'+themes[path]+'")','important');
})();
