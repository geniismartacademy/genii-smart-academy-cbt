const SUPABASE_URL = "https://loeckvakxiylypvjpirj.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_86JH-ITUUyeoXujy4Cg7tw_TtbZrqoV";
// Expose the Supabase client as a browser-global variable so every classic
// script (login, shared utilities and dashboards) can access the same client.
// Keeping the declaration as `var` also prevents a missing/failed SDK load
// from producing a second, confusing "dbClient is not defined" error.
var dbClient = null;
try {
  if (!window.supabase || typeof window.supabase.createClient !== 'function') {
    throw new Error('The Supabase JavaScript library did not load. Check your internet connection or CDN access, then refresh this page.');
  }
  // Remove the old localStorage token from earlier CBT releases. New logins are
  // kept in this browser tab only, so closing the tab requires signing in again.
  try { localStorage.removeItem('sb-loeckvakxiylypvjpirj-auth-token'); } catch (e) {}
  dbClient = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY, {
    auth: {
      storage: window.sessionStorage,
      storageKey: 'genii-cbt-tab-auth',
      persistSession: true,
      autoRefreshToken: true,
      detectSessionInUrl: true
    }
  });
  window.dbClient = dbClient;
} catch (error) {
  window.__SUPABASE_INIT_ERROR__ = error;
  console.error('Genii CBT Supabase initialization failed:', error);
}




