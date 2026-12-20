// Configuration publique Supabase du site LEROC.
// La clé Publishable est conçue pour être utilisée dans le navigateur.
// Ne jamais ajouter ici une Secret key ou une clé service_role.
window.LEROC_SUPABASE_URL = "https://ddczbymxzfkvajmdbtqe.supabase.co";
window.LEROC_SUPABASE_PUBLISHABLE_KEY = "sb_publishable_PPaAsHnmRyJxdgJTFEB-NQ_asj5n8Dp";

// Client Supabase unique partagé par toutes les pages et tous les scripts.
// Évite plusieurs instances Auth concurrentes utilisant le même stockage de session.
if (window.supabase && window.LEROC_SUPABASE_URL && window.LEROC_SUPABASE_PUBLISHABLE_KEY && !window.LEROC_SUPABASE_CLIENT) {
  window.LEROC_SUPABASE_CLIENT = window.supabase.createClient(
    window.LEROC_SUPABASE_URL,
    window.LEROC_SUPABASE_PUBLISHABLE_KEY,
    { auth: { flowType: 'implicit', detectSessionInUrl: true, persistSession: true } }
  );
}
