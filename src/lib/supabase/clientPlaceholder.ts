import { env } from '../../config/env';

/**
 * Stage 1 Backend Readiness Descriptor.
 *
 * This module intentionally does NOT establish a mock database or fake auth session.
 * In Stage 2, `@supabase/supabase-js` (`createClient(env.supabaseUrl, env.supabaseAnonKey)`)
 * will replace this descriptor using Row-Level Security (RLS) policies on PostgreSQL.
 */
export interface BackendIntegrationStatus {
  stage: 'foundation';
  provider: 'supabase_pending';
  configured: boolean;
  plannedCapabilities: readonly string[];
}

export function getBackendIntegrationStatus(): BackendIntegrationStatus {
  return {
    stage: 'foundation',
    provider: 'supabase_pending',
    configured: env.isSupabaseConfigured,
    plannedCapabilities: [
      'Supabase Authentication & Session Management',
      'PostgreSQL Student & Department Records',
      'Student Verification & Approval Workflow',
      'HOC Role Permissions via RLS',
      'Community Feed & File Storage Buckets',
      'Realtime Announcements & Notifications',
    ],
  };
}
