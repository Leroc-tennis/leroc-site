// Navigation mobile
const toggle = document.querySelector('.menu-toggle');
const nav = document.querySelector('#main-nav');
if (toggle && nav) {
  toggle.addEventListener('click', () => {
    const isOpen = nav.classList.toggle('open');
    toggle.setAttribute('aria-expanded', String(isOpen));
  });
  nav.querySelectorAll('a').forEach(link => link.addEventListener('click', () => {
    nav.classList.remove('open');
    toggle.setAttribute('aria-expanded', 'false');
  }));
}

// Authentification de l'espace adhérents LEROC
const signupForm = document.querySelector('#signup-form');
const loginForm = document.querySelector('#login-form');

if (signupForm && loginForm) {
  const signupMessage = document.querySelector('#signup-message');
  const loginMessage = document.querySelector('#login-message');
  const logoutButton = document.querySelector('#logout-button');

  if (!window.supabase || !window.LEROC_SUPABASE_URL || !window.LEROC_SUPABASE_PUBLISHABLE_KEY) {
    signupMessage.textContent = "Le service d'inscription n'est pas disponible pour le moment. Merci de réessayer plus tard.";
    loginMessage.textContent = "Le service de connexion n'est pas disponible pour le moment.";
  } else {
    const client = window.supabase.createClient(
      window.LEROC_SUPABASE_URL,
      window.LEROC_SUPABASE_PUBLISHABLE_KEY
    );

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
          rejected: "Votre demande de compte n'a pas été acceptée. Vous pouvez contacter le club pour obtenir des informations.",
          disabled: "Votre compte a été désactivé. Merci de contacter un responsable du LEROC."
        };
        loginMessage.textContent = messages[profile.status] || "Votre compte n'est pas encore autorisé à accéder à cet espace.";
        logoutButton.hidden = true;
        return;
      }

      loginMessage.textContent = "Bonjour " + (profile.first_name || "") + " ! Votre compte est validé. Les rubriques réservées seront accessibles depuis votre espace.";
      logoutButton.hidden = false;
    };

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
        loginMessage.textContent = "Connexion impossible : vérifiez votre adresse e-mail et votre mot de passe, ainsi que la confirmation de votre adresse e-mail.";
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
      if (data.session) showProfileStatus(data.session.user);
    });
  }
}
