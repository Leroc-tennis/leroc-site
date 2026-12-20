/* Contrôle centralisé des accès aux pages LEROC.
   Les niveaux sont lus dans site_access_settings et les profils dans profiles. */
(function () {
  "use strict";

  const pageKeys = {
    "index.html": "accueil",
    "le-club.html": "le-club",
    "presentation.html": "presentation",
    "installations.html": "installations",
    "administration-club.html": "administration-club",
    "bureau.html": "administration-club",
    "commissions.html": "administration-club",
    "conseil-administration.html": "administration-club",
    "contacter-club.html": "administration-club",
    "documents-reglementaires.html": "administration-club",
    "enseignants-dirigeants.html": "administration-club",
    "competitions.html": "competitions",
    "tournois.html": "competitions",
    "actualites.html": "actualites",
    "partenaires.html": "partenaires",
    "plus.html": "plus",
    "boutique.html": "boutique",
    "calendrier.html": "calendrier",
    "actu-tennis.html": "actu-tennis",
    "acces-horaires.html": "acces-horaires",
    "galerie-photos.html": "galerie-photos",
    "documents-utiles.html": "documents-utiles",
    "liens-utiles.html": "liens-utiles"
  };

  function keyForLink(anchor) {
    try {
      const url = new URL(anchor.getAttribute("href"), window.location.href);
      const file = url.pathname.split("/").pop() || "index.html";
      if (url.hash === "#competitions") return "competitions";
      if (url.hash === "#actualites") return "actualites";
      return pageKeys[file] || null;
    } catch (_) {
      return null;
    }
  }

  function permitted(level, user) {
    if (level === "public") return true;
    if (!user || !user.profile) return false;
    const profile = user.profile;
    const approved = profile.status === "approved";
    if (!approved) return false;
    if (level === "admins") return profile.role === "admin";
    if (level === "ca") return profile.role === "ca" || profile.role === "admin";
    return level === "members" || level === "public";
  }

  function showDenied(message) {
    const main = document.querySelector("main");
    if (main) main.hidden = true;
    const notice = document.createElement("section");
    notice.className = "content-section";
    notice.setAttribute("role", "alert");
    notice.style.maxWidth = "760px";
    notice.style.margin = "48px auto";
    notice.innerHTML = '<div class="section-heading"><p class="eyebrow">Accès au site</p><h1>Accès réservé</h1></div><p></p><p><a class="text-link" href="espace-adherents.html">Accéder à mon espace adhérents →</a></p>';
    notice.querySelector("p:nth-of-type(2)").textContent = message;
    if (main && main.parentNode) main.parentNode.insertBefore(notice, main);
    else document.body.append(notice);
  }

  async function start() {
    const file = window.location.pathname.split("/").pop() || "index.html";
    const currentKey = pageKeys[file];
    if (!currentKey) return;

    if (!window.supabase || !window.LEROC_SUPABASE_URL || !window.LEROC_SUPABASE_PUBLISHABLE_KEY) {
      showDenied("Le contrôle des accès est momentanément indisponible. Réessayez dans quelques instants.");
      return;
    }

    try {
      const client = window.supabase.createClient(
        window.LEROC_SUPABASE_URL,
        window.LEROC_SUPABASE_PUBLISHABLE_KEY,
        { auth: { flowType: "implicit", detectSessionInUrl: true, persistSession: true } }
      );
      const [settingsResult, sessionResult] = await Promise.all([
        client.from("site_access_settings").select("section_key,access_level"),
        client.auth.getSession()
      ]);

      if (settingsResult.error) throw settingsResult.error;
      if (sessionResult.error) throw sessionResult.error;

      const settings = new Map((settingsResult.data || []).map(row => [row.section_key, row.access_level]));
      const session = sessionResult.data.session;
      let user = null;

      const needsProfile = Array.from(settings.values()).some(level => level !== "public");
      if (session && needsProfile) {
        const { data: profile, error } = await client
          .from("profiles")
          .select("status,role")
          .eq("id", session.user.id)
          .single();
        if (!error && profile) user = { profile };
      }

      // Masquer les liens vers les pages auxquelles ce visiteur n'a pas accès.
      document.querySelectorAll("a[href]").forEach(anchor => {
        const key = keyForLink(anchor);
        if (!key) return;
        // La rubrique Plus doit toujours rester visible pour permettre la connexion.
        const level = key === "plus" ? "public" : settings.get(key);
        if (!level || !permitted(level, user)) {
          anchor.hidden = true;
          anchor.setAttribute("aria-hidden", "true");
        }
      });

      // La page Plus reste publique, même si un ancien réglage Supabase la marque privée.
      const currentLevel = currentKey === "plus" ? "public" : settings.get(currentKey);
      if (!currentLevel || !permitted(currentLevel, user)) {
        showDenied(currentLevel === "admins"
          ? "Cette rubrique est réservée aux administrateurs validés du LEROC."
          : "Cette rubrique est réservée aux adhérents dont le compte a été validé par le club.");
      }
    } catch (error) {
      console.error("Contrôle des accès LEROC impossible.", error);
      showDenied("Impossible de vérifier vos droits pour le moment. Réessayez dans quelques instants.");
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", start, { once: true });
  } else {
    start();
  }
})();