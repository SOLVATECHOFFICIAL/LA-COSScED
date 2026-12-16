/**
 * Frontend environment configuration for LA'COSScED.
 * Only public Vite variables (`VITE_*`) are read in client code.
 * Never place service-role keys or private secrets in frontend modules.
 */

export interface AppEnvironment {
  appName: string;
  supabaseUrl: string;
  supabaseAnonKey: string;
  isSupabaseConfigured: boolean;
}

const supabaseUrl = (import.meta.env.VITE_SUPABASE_URL ?? '').trim();
const supabaseAnonKey = (import.meta.env.VITE_SUPABASE_ANON_KEY ?? '').trim();

export const env: AppEnvironment = {
  appName: (import.meta.env.VITE_APP_NAME ?? "LA'COSScED").trim() || "LA'COSScED",
  supabaseUrl,
  supabaseAnonKey,
  isSupabaseConfigured: Boolean(supabaseUrl && supabaseAnonKey),
};
