-- ============================================================================
-- LA'COSScED — Stage 2 Initial Database Architecture & Row-Level Security
-- Migration: supabase/migrations/0001_initial_schema.sql
--
-- IMPORTANT:
--   - Review this file carefully before applying to your Supabase project.
--   - Do NOT store secret keys or service_role credentials in client code.
--   - After applying this migration, bootstrap your first Developer Admin row
--     manually in the Supabase SQL Editor (see setup documentation).
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- 0. EXTENSIONS & CUSTOM TYPES
-- ----------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS pgcrypto;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'student_approval_status') THEN
    CREATE TYPE public.student_approval_status AS ENUM ('pending', 'approved', 'rejected');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'leadership_position_type') THEN
    CREATE TYPE public.leadership_position_type AS ENUM ('general_hoc', 'department_hoc');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'leadership_appointment_status') THEN
    CREATE TYPE public.leadership_appointment_status AS ENUM ('active', 'vacated', 'revoked');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'community_post_kind') THEN
    CREATE TYPE public.community_post_kind AS ENUM ('anonymous', 'official');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'timetable_kind') THEN
    CREATE TYPE public.timetable_kind AS ENUM ('lecture', 'test', 'examination');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'academic_resource_kind') THEN
    CREATE TYPE public.academic_resource_kind AS ENUM (
      'assignment',
      'lecture_note',
      'pdf_document',
      'past_question',
      'syllabus',
      'other'
    );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'resource_access_scope') THEN
    CREATE TYPE public.resource_access_scope AS ENUM ('department_approved', 'cohort_approved');
  END IF;
END
$$;

-- ----------------------------------------------------------------------------
-- 1. GENERIC TIMESTAMP TRIGGER
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- ----------------------------------------------------------------------------
-- 2. DEVELOPER AUTHORITY TABLE (DATABASE-ENFORCED, NO CLIENT TRUST)
-- ----------------------------------------------------------------------------
-- Only rows in this table (managed directly via SQL Editor / service_role)
-- confer Developer Administrator privileges. Client JWT metadata or emails
-- are NEVER trusted for privilege checks.
CREATE TABLE public.developer_admins (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  label text NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  granted_at timestamptz NOT NULL DEFAULT now(),
  notes text
);

ALTER TABLE public.developer_admins ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 3. COHORTS & DEPARTMENTS (POPULATED LATER WITH VERIFIED RECORDS)
-- ----------------------------------------------------------------------------
CREATE TABLE public.cohorts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  academic_year text NOT NULL,
  is_current boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Enforce at most one current COSScED cohort at any point in time
CREATE UNIQUE INDEX uq_cohorts_single_current
  ON public.cohorts (is_current)
  WHERE is_current = true;

CREATE TRIGGER trg_cohorts_updated_at
  BEFORE UPDATE ON public.cohorts
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.cohorts ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.departments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  name text NOT NULL UNIQUE,
  description text,
  is_active boolean NOT NULL DEFAULT false,
  hoc_confirmed boolean NOT NULL DEFAULT false,
  hoc_confirmed_at timestamptz,
  hoc_confirmed_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_departments_active ON public.departments (is_active);

CREATE TRIGGER trg_departments_updated_at
  BEFORE UPDATE ON public.departments
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.departments ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.guard_department_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF public.is_developer_admin() THEN
    RETURN NEW;
  END IF;

  -- Active department HOCs may only confirm their department assignment
  IF NEW.code IS DISTINCT FROM OLD.code
     OR NEW.name IS DISTINCT FROM OLD.name
     OR NEW.description IS DISTINCT FROM OLD.description
     OR NEW.is_active IS DISTINCT FROM OLD.is_active
     OR NEW.created_by IS DISTINCT FROM OLD.created_by THEN
    RAISE EXCEPTION 'Only the website developer can modify department core configuration';
  END IF;

  IF NEW.hoc_confirmed IS DISTINCT FROM OLD.hoc_confirmed THEN
    NEW.hoc_confirmed_by := auth.uid();
    NEW.hoc_confirmed_at := now();
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_department_update
  BEFORE UPDATE ON public.departments
  FOR EACH ROW EXECUTE FUNCTION public.guard_department_update();

-- ----------------------------------------------------------------------------
-- 4. STUDENT PROFILES & APPROVAL HISTORY
-- ----------------------------------------------------------------------------
CREATE TABLE public.student_profiles (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  first_name text NOT NULL CHECK (char_length(trim(first_name)) >= 2),
  middle_name text,
  surname text NOT NULL CHECK (char_length(trim(surname)) >= 2),
  whatsapp_number text NOT NULL CHECK (char_length(trim(whatsapp_number)) >= 7),
  email text NOT NULL UNIQUE,
  department_id uuid NOT NULL REFERENCES public.departments(id) ON DELETE RESTRICT,
  cohort_id uuid NOT NULL REFERENCES public.cohorts(id) ON DELETE RESTRICT,
  academic_level smallint NOT NULL DEFAULT 100 CHECK (academic_level IN (100, 200, 300, 400)),
  approval_status public.student_approval_status NOT NULL DEFAULT 'pending',
  reviewed_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  reviewed_at timestamptz,
  rejection_reason text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_student_profiles_department ON public.student_profiles (department_id);
CREATE INDEX idx_student_profiles_cohort ON public.student_profiles (cohort_id);
CREATE INDEX idx_student_profiles_approval_status ON public.student_profiles (approval_status);

CREATE TRIGGER trg_student_profiles_updated_at
  BEFORE UPDATE ON public.student_profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.student_profiles ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.student_approval_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES public.student_profiles(id) ON DELETE CASCADE,
  previous_status public.student_approval_status,
  new_status public.student_approval_status NOT NULL,
  reviewer_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  reviewer_role text NOT NULL,
  note text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_student_approval_history_student
  ON public.student_approval_history (student_id, created_at DESC);

ALTER TABLE public.student_approval_history ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 5. LEADERSHIP POSITIONS & APPOINTMENT HISTORY
-- ----------------------------------------------------------------------------
CREATE TABLE public.leadership_positions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  position_type public.leadership_position_type NOT NULL,
  department_id uuid REFERENCES public.departments(id) ON DELETE RESTRICT,
  title text NOT NULL,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_leadership_position_scope CHECK (
    (position_type = 'general_hoc' AND department_id IS NULL)
    OR (position_type = 'department_hoc' AND department_id IS NOT NULL)
  )
);

-- Exactly one General HOC position across the entire platform
CREATE UNIQUE INDEX uq_single_general_hoc_position
  ON public.leadership_positions (position_type)
  WHERE position_type = 'general_hoc';

-- Exactly one HOC position per department
CREATE UNIQUE INDEX uq_single_department_hoc_position
  ON public.leadership_positions (department_id)
  WHERE position_type = 'department_hoc';

ALTER TABLE public.leadership_positions ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.leadership_appointments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  position_id uuid NOT NULL REFERENCES public.leadership_positions(id) ON DELETE RESTRICT,
  holder_user_id uuid NOT NULL REFERENCES public.student_profiles(id) ON DELETE RESTRICT,
  status public.leadership_appointment_status NOT NULL DEFAULT 'active',
  appointed_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  appointed_at timestamptz NOT NULL DEFAULT now(),
  appointment_note text,
  ended_by uuid REFERENCES auth.users(id) ON DELETE RESTRICT,
  ended_at timestamptz,
  end_reason text,
  CONSTRAINT chk_leadership_ended_metadata CHECK (
    (status = 'active' AND ended_at IS NULL AND ended_by IS NULL)
    OR (status IN ('vacated', 'revoked') AND ended_at IS NOT NULL AND ended_by IS NOT NULL)
  )
);

-- Enforce at database level that a position must be explicitly vacated or
-- revoked before a new active holder can be appointed.
CREATE UNIQUE INDEX uq_one_active_holder_per_position
  ON public.leadership_appointments (position_id)
  WHERE status = 'active';

-- Prevent the same user from holding two active HOC positions simultaneously
CREATE UNIQUE INDEX uq_one_active_position_per_holder
  ON public.leadership_appointments (holder_user_id)
  WHERE status = 'active';

CREATE INDEX idx_leadership_appointments_holder
  ON public.leadership_appointments (holder_user_id, status);

ALTER TABLE public.leadership_appointments ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 6. SECURITY HELPER FUNCTIONS (SECURITY DEFINER, LOCKED SEARCH_PATH)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.is_developer_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.developer_admins da
    WHERE da.user_id = auth.uid()
      AND da.is_active = true
  );
$$;

CREATE OR REPLACE FUNCTION public.is_approved_student()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.student_profiles sp
    WHERE sp.id = auth.uid()
      AND sp.approval_status = 'approved'
  );
$$;

CREATE OR REPLACE FUNCTION public.current_student_department_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT sp.department_id
  FROM public.student_profiles sp
  WHERE sp.id = auth.uid()
    AND sp.approval_status = 'approved';
$$;

CREATE OR REPLACE FUNCTION public.is_active_general_hoc()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.leadership_appointments la
    JOIN public.leadership_positions lp ON lp.id = la.position_id
    JOIN public.student_profiles sp ON sp.id = la.holder_user_id
    WHERE la.holder_user_id = auth.uid()
      AND la.status = 'active'
      AND lp.position_type = 'general_hoc'
      AND sp.approval_status = 'approved'
  );
$$;

CREATE OR REPLACE FUNCTION public.is_active_department_hoc(p_department_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.leadership_appointments la
    JOIN public.leadership_positions lp ON lp.id = la.position_id
    JOIN public.student_profiles sp ON sp.id = la.holder_user_id
    WHERE la.holder_user_id = auth.uid()
      AND la.status = 'active'
      AND lp.position_type = 'department_hoc'
      AND lp.department_id = p_department_id
      AND sp.approval_status = 'approved'
  );
$$;

CREATE OR REPLACE FUNCTION public.is_active_any_hoc()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.leadership_appointments la
    JOIN public.student_profiles sp ON sp.id = la.holder_user_id
    WHERE la.holder_user_id = auth.uid()
      AND la.status = 'active'
      AND sp.approval_status = 'approved'
  );
$$;

-- Trigger guards for student_profiles integrity
CREATE OR REPLACE FUNCTION public.guard_student_profile_insert()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_current_cohort_id uuid;
  v_dept_active boolean;
BEGIN
  IF NOT public.is_developer_admin() THEN
    -- Self-registering students must bind to their own auth.uid()
    IF NEW.id <> auth.uid() THEN
      RAISE EXCEPTION 'Cannot create profile for another user';
    END IF;

    -- All new students start at 100 Level and pending approval
    NEW.academic_level := 100;
    NEW.approval_status := 'pending';
    NEW.reviewed_by := NULL;
    NEW.reviewed_at := NULL;
    NEW.rejection_reason := NULL;

    -- Bind to the active COSScED cohort
    SELECT id INTO v_current_cohort_id
    FROM public.cohorts
    WHERE is_current = true
    LIMIT 1;

    IF v_current_cohort_id IS NULL THEN
      RAISE EXCEPTION 'No active COSScED cohort is currently configured';
    END IF;
    NEW.cohort_id := v_current_cohort_id;

    -- Require an active department
    SELECT is_active INTO v_dept_active
    FROM public.departments
    WHERE id = NEW.department_id;

    IF COALESCE(v_dept_active, false) = false THEN
      RAISE EXCEPTION 'Selected department is not active for registration';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_student_profile_insert
  BEFORE INSERT ON public.student_profiles
  FOR EACH ROW EXECUTE FUNCTION public.guard_student_profile_insert();

CREATE OR REPLACE FUNCTION public.guard_student_profile_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  -- Developer Admins and privileged review RPCs (running as postgres/definer)
  -- bypass ordinary student field locks; regular client updates are locked.
  IF current_setting('app.bypass_profile_guard', true) = 'true'
     OR public.is_developer_admin() THEN
    RETURN NEW;
  END IF;

  -- Ordinary students cannot escalate approval status, cohort, level, or review fields
  IF NEW.approval_status IS DISTINCT FROM OLD.approval_status
     OR NEW.reviewed_by IS DISTINCT FROM OLD.reviewed_by
     OR NEW.reviewed_at IS DISTINCT FROM OLD.reviewed_at
     OR NEW.rejection_reason IS DISTINCT FROM OLD.rejection_reason
     OR NEW.academic_level IS DISTINCT FROM OLD.academic_level
     OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
     OR NEW.email IS DISTINCT FROM OLD.email THEN
    RAISE EXCEPTION 'Students cannot modify protected academic or approval fields';
  END IF;

  -- Once approved, students cannot unilaterally switch departments
  IF OLD.approval_status = 'approved'
     AND NEW.department_id IS DISTINCT FROM OLD.department_id THEN
    RAISE EXCEPTION 'Approved students cannot unilaterally change department';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_student_profile_update
  BEFORE UPDATE ON public.student_profiles
  FOR EACH ROW EXECUTE FUNCTION public.guard_student_profile_update();

-- ----------------------------------------------------------------------------
-- 7. COMMUNITY (PRIVACY-SAFE ANONYMOUS POSTS, OFFICIAL POSTS, MEDIA, ENGAGEMENT)
-- ----------------------------------------------------------------------------
-- NOTE ON ANONYMITY ARCHITECTURE:
--   For `post_kind = 'anonymous'`, `public_author_id` is ALWAYS NULL (enforced
--   by CHECK constraint). Real author identity is stored exclusively in
--   `community_post_identities`, which ordinary students CANNOT query.
--   For `post_kind = 'official'`, `public_author_id` and `official_role_label`
--   are permanently stored so historical official authorship remains intact even
--   if an HOC appointment is later vacated or revoked.
CREATE TABLE public.community_posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  post_kind public.community_post_kind NOT NULL,
  title text,
  body text NOT NULL CHECK (char_length(trim(body)) > 0),
  department_id uuid REFERENCES public.departments(id) ON DELETE SET NULL,
  public_author_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  official_role_label text CHECK (
    official_role_label IN ('general_hoc', 'department_hoc', 'developer_admin')
  ),
  official_appointment_id uuid REFERENCES public.leadership_appointments(id) ON DELETE SET NULL,
  like_count integer NOT NULL DEFAULT 0 CHECK (like_count >= 0),
  comment_count integer NOT NULL DEFAULT 0 CHECK (comment_count >= 0),
  is_deleted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_post_anonymity_integrity CHECK (
    (post_kind = 'anonymous'
      AND public_author_id IS NULL
      AND official_role_label IS NULL
      AND official_appointment_id IS NULL)
    OR
    (post_kind = 'official'
      AND public_author_id IS NOT NULL
      AND official_role_label IS NOT NULL)
  )
);

CREATE INDEX idx_community_posts_feed
  ON public.community_posts (is_deleted, created_at DESC);
CREATE INDEX idx_community_posts_department
  ON public.community_posts (department_id, created_at DESC);

CREATE TRIGGER trg_community_posts_updated_at
  BEFORE UPDATE ON public.community_posts
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY;

-- Private authorship table: never readable by ordinary students
CREATE TABLE public.community_post_identities (
  post_id uuid PRIMARY KEY REFERENCES public.community_posts(id) ON DELETE CASCADE,
  author_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_community_post_identities_author
  ON public.community_post_identities (author_id);

ALTER TABLE public.community_post_identities ENABLE ROW LEVEL SECURITY;

-- Post media: strictly max 4 images per post
CREATE TABLE public.community_post_media (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id uuid NOT NULL REFERENCES public.community_posts(id) ON DELETE CASCADE,
  storage_bucket text NOT NULL DEFAULT 'community-media',
  storage_path text NOT NULL,
  mime_type text NOT NULL CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp')),
  file_size_bytes integer NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 5242880),
  position smallint NOT NULL CHECK (position BETWEEN 1 AND 4),
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_community_post_media_position UNIQUE (post_id, position)
);

CREATE INDEX idx_community_post_media_post
  ON public.community_post_media (post_id, position);

ALTER TABLE public.community_post_media ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.enforce_max_four_post_images()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
  v_existing_count integer;
BEGIN
  -- Lock parent post row to prevent concurrent uploads bypassing the 4-image limit
  PERFORM 1 FROM public.community_posts WHERE id = NEW.post_id FOR UPDATE;

  SELECT COUNT(*) INTO v_existing_count
  FROM public.community_post_media
  WHERE post_id = NEW.post_id;

  IF v_existing_count >= 4 THEN
    RAISE EXCEPTION 'A community post cannot contain more than 4 images';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_enforce_max_four_post_images
  BEFORE INSERT ON public.community_post_media
  FOR EACH ROW EXECUTE FUNCTION public.enforce_max_four_post_images();

-- Post likes (individual user_ids kept private; aggregate count maintained on community_posts)
CREATE TABLE public.community_post_likes (
  post_id uuid NOT NULL REFERENCES public.community_posts(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (post_id, user_id)
);

ALTER TABLE public.community_post_likes ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.sync_post_like_count()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  PERFORM set_config('app.bypass_post_counter_guard', 'true', true);
  IF TG_OP = 'INSERT' THEN
    UPDATE public.community_posts SET like_count = like_count + 1 WHERE id = NEW.post_id;
    RETURN NEW;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE public.community_posts SET like_count = GREATEST(like_count - 1, 0) WHERE id = OLD.post_id;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$;

CREATE TRIGGER trg_sync_post_like_count
  AFTER INSERT OR DELETE ON public.community_post_likes
  FOR EACH ROW EXECUTE FUNCTION public.sync_post_like_count();

-- Comments & nested replies (same privacy-safe identity separation)
CREATE TABLE public.community_comments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id uuid NOT NULL REFERENCES public.community_posts(id) ON DELETE CASCADE,
  parent_comment_id uuid REFERENCES public.community_comments(id) ON DELETE CASCADE,
  is_anonymous boolean NOT NULL DEFAULT true,
  public_author_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  official_role_label text CHECK (
    official_role_label IN ('general_hoc', 'department_hoc', 'developer_admin')
  ),
  body text NOT NULL CHECK (char_length(trim(body)) > 0),
  is_deleted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_comment_anonymity_integrity CHECK (
    (is_anonymous = true AND public_author_id IS NULL AND official_role_label IS NULL)
    OR
    (is_anonymous = false AND public_author_id IS NOT NULL AND official_role_label IS NOT NULL)
  )
);

CREATE INDEX idx_community_comments_post
  ON public.community_comments (post_id, created_at ASC);
CREATE INDEX idx_community_comments_parent
  ON public.community_comments (parent_comment_id);

CREATE TRIGGER trg_community_comments_updated_at
  BEFORE UPDATE ON public.community_comments
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.community_comments ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.community_comment_identities (
  comment_id uuid PRIMARY KEY REFERENCES public.community_comments(id) ON DELETE CASCADE,
  author_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_community_comment_identities_author
  ON public.community_comment_identities (author_id);

ALTER TABLE public.community_comment_identities ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.sync_post_comment_count()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  PERFORM set_config('app.bypass_post_counter_guard', 'true', true);
  IF TG_OP = 'INSERT' AND NEW.is_deleted = false THEN
    UPDATE public.community_posts SET comment_count = comment_count + 1 WHERE id = NEW.post_id;
  ELSIF TG_OP = 'UPDATE' AND OLD.is_deleted = false AND NEW.is_deleted = true THEN
    UPDATE public.community_posts SET comment_count = GREATEST(comment_count - 1, 0) WHERE id = NEW.post_id;
  ELSIF TG_OP = 'DELETE' AND OLD.is_deleted = false THEN
    UPDATE public.community_posts SET comment_count = GREATEST(comment_count - 1, 0) WHERE id = OLD.post_id;
  END IF;
  RETURN NULL;
END;
$$;

CREATE TRIGGER trg_sync_post_comment_count
  AFTER INSERT OR UPDATE OR DELETE ON public.community_comments
  FOR EACH ROW EXECUTE FUNCTION public.sync_post_comment_count();

-- Prevent post/comment owners from mutating kind, authorship, or aggregate counters
CREATE OR REPLACE FUNCTION public.guard_community_post_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF current_setting('app.bypass_post_counter_guard', true) = 'true'
     OR public.is_developer_admin() THEN
    RETURN NEW;
  END IF;

  IF NEW.post_kind IS DISTINCT FROM OLD.post_kind
     OR NEW.public_author_id IS DISTINCT FROM OLD.public_author_id
     OR NEW.official_role_label IS DISTINCT FROM OLD.official_role_label
     OR NEW.official_appointment_id IS DISTINCT FROM OLD.official_appointment_id
     OR NEW.like_count IS DISTINCT FROM OLD.like_count
     OR NEW.comment_count IS DISTINCT FROM OLD.comment_count THEN
    RAISE EXCEPTION 'Cannot alter post authorship, classification, or counters';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_community_post_update
  BEFORE UPDATE ON public.community_posts
  FOR EACH ROW EXECUTE FUNCTION public.guard_community_post_update();

CREATE OR REPLACE FUNCTION public.guard_community_comment_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF public.is_developer_admin() THEN
    RETURN NEW;
  END IF;

  IF NEW.post_id IS DISTINCT FROM OLD.post_id
     OR NEW.parent_comment_id IS DISTINCT FROM OLD.parent_comment_id
     OR NEW.is_anonymous IS DISTINCT FROM OLD.is_anonymous
     OR NEW.public_author_id IS DISTINCT FROM OLD.public_author_id
     OR NEW.official_role_label IS DISTINCT FROM OLD.official_role_label THEN
    RAISE EXCEPTION 'Cannot alter comment authorship, anonymity, or thread parent';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_community_comment_update
  BEFORE UPDATE ON public.community_comments
  FOR EACH ROW EXECUTE FUNCTION public.guard_community_comment_update();

-- Ownership helpers (return boolean ONLY; never expose author_id)
CREATE OR REPLACE FUNCTION public.is_post_owner(p_post_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.community_post_identities cpi
    WHERE cpi.post_id = p_post_id
      AND cpi.author_id = auth.uid()
  );
$$;

CREATE OR REPLACE FUNCTION public.is_comment_owner(p_comment_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.community_comment_identities cci
    WHERE cci.comment_id = p_comment_id
      AND cci.author_id = auth.uid()
  );
$$;

-- ----------------------------------------------------------------------------
-- 8. ACADEMIC RESOURCES & TIMETABLES WITH VERSION HISTORY
-- ----------------------------------------------------------------------------
CREATE TABLE public.timetables (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  department_id uuid REFERENCES public.departments(id) ON DELETE RESTRICT,
  cohort_id uuid NOT NULL REFERENCES public.cohorts(id) ON DELETE RESTRICT,
  academic_level smallint NOT NULL CHECK (academic_level IN (100, 200, 300, 400)),
  timetable_kind public.timetable_kind NOT NULL,
  title text NOT NULL,
  access_scope public.resource_access_scope NOT NULL DEFAULT 'department_approved',
  is_active boolean NOT NULL DEFAULT true,
  created_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_timetables_scope
  ON public.timetables (department_id, academic_level, timetable_kind, is_active);

CREATE TRIGGER trg_timetables_updated_at
  BEFORE UPDATE ON public.timetables
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.timetables ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.timetable_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  timetable_id uuid NOT NULL REFERENCES public.timetables(id) ON DELETE CASCADE,
  version_number integer NOT NULL CHECK (version_number >= 1),
  change_summary text,
  storage_bucket text NOT NULL DEFAULT 'academic-files',
  storage_path text NOT NULL,
  file_name text NOT NULL,
  mime_type text NOT NULL,
  file_size_bytes bigint NOT NULL CHECK (file_size_bytes > 0),
  is_current boolean NOT NULL DEFAULT false,
  uploaded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_timetable_version_number UNIQUE (timetable_id, version_number)
);

-- Enforce single active version per timetable
CREATE UNIQUE INDEX uq_timetable_single_current_version
  ON public.timetable_versions (timetable_id)
  WHERE is_current = true;

CREATE INDEX idx_timetable_versions_lookup
  ON public.timetable_versions (timetable_id, version_number DESC);

ALTER TABLE public.timetable_versions ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.academic_resources (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  department_id uuid NOT NULL REFERENCES public.departments(id) ON DELETE RESTRICT,
  cohort_id uuid NOT NULL REFERENCES public.cohorts(id) ON DELETE RESTRICT,
  academic_level smallint NOT NULL CHECK (academic_level IN (100, 200, 300, 400)),
  resource_kind public.academic_resource_kind NOT NULL,
  course_code text,
  title text NOT NULL,
  description text,
  due_at timestamptz,
  storage_bucket text NOT NULL DEFAULT 'academic-files',
  storage_path text NOT NULL,
  file_name text NOT NULL,
  mime_type text NOT NULL,
  file_size_bytes bigint NOT NULL CHECK (file_size_bytes > 0),
  access_scope public.resource_access_scope NOT NULL DEFAULT 'department_approved',
  is_published boolean NOT NULL DEFAULT true,
  uploaded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_academic_resources_dept_level
  ON public.academic_resources (department_id, academic_level, is_published, created_at DESC);

CREATE TRIGGER trg_academic_resources_updated_at
  BEFORE UPDATE ON public.academic_resources
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.academic_resources ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 9. NOTIFICATIONS, PREFERENCES & WEB PUSH SUBSCRIPTIONS
-- ----------------------------------------------------------------------------
CREATE TABLE public.notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  recipient_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  notification_type text NOT NULL CHECK (
    notification_type IN (
      'approval_update',
      'official_post',
      'academic_resource',
      'timetable_update',
      'leadership_change',
      'system'
    )
  ),
  title text NOT NULL,
  body text NOT NULL,
  link_path text,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  is_read boolean NOT NULL DEFAULT false,
  read_at timestamptz,
  delivered_via_push boolean NOT NULL DEFAULT false,
  push_attempted_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_notifications_recipient_unread
  ON public.notifications (recipient_id, is_read, created_at DESC);

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.guard_notification_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF public.is_developer_admin() THEN
    RETURN NEW;
  END IF;

  IF NEW.recipient_id IS DISTINCT FROM OLD.recipient_id
     OR NEW.notification_type IS DISTINCT FROM OLD.notification_type
     OR NEW.title IS DISTINCT FROM OLD.title
     OR NEW.body IS DISTINCT FROM OLD.body
     OR NEW.link_path IS DISTINCT FROM OLD.link_path
     OR NEW.metadata IS DISTINCT FROM OLD.metadata
     OR NEW.delivered_via_push IS DISTINCT FROM OLD.delivered_via_push
     OR NEW.push_attempted_at IS DISTINCT FROM OLD.push_attempted_at THEN
    RAISE EXCEPTION 'Recipients may only update notification read status';
  END IF;

  IF NEW.is_read = true AND OLD.is_read = false AND NEW.read_at IS NULL THEN
    NEW.read_at := now();
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_notification_update
  BEFORE UPDATE ON public.notifications
  FOR EACH ROW EXECUTE FUNCTION public.guard_notification_update();

CREATE TABLE public.notification_preferences (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  in_app_enabled boolean NOT NULL DEFAULT true,
  web_push_enabled boolean NOT NULL DEFAULT false,
  official_posts_enabled boolean NOT NULL DEFAULT true,
  academic_updates_enabled boolean NOT NULL DEFAULT true,
  timetable_updates_enabled boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_notification_preferences_updated_at
  BEFORE UPDATE ON public.notification_preferences
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.notification_preferences ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.push_subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  endpoint text NOT NULL UNIQUE,
  p256dh_key text NOT NULL,
  auth_secret text NOT NULL,
  user_agent text,
  is_active boolean NOT NULL DEFAULT true,
  last_used_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_push_subscriptions_user
  ON public.push_subscriptions (user_id, is_active);

CREATE TRIGGER trg_push_subscriptions_updated_at
  BEFORE UPDATE ON public.push_subscriptions
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.push_subscriptions ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 10. ADMINISTRATIVE AUDIT LOGS (APPEND-ONLY)
-- ----------------------------------------------------------------------------
CREATE TABLE public.admin_audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  actor_role text NOT NULL,
  action text NOT NULL,
  target_table text NOT NULL,
  target_id text,
  details jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_admin_audit_logs_created_at
  ON public.admin_audit_logs (created_at DESC);

ALTER TABLE public.admin_audit_logs ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 11. PRIVILEGED DATABASE FUNCTIONS (RPCs FOR SECURE WORKFLOWS)
-- ----------------------------------------------------------------------------

-- 11.1 Review Student Approval (Developer Admin, General HOC, or Matching Dept HOC)
CREATE OR REPLACE FUNCTION public.review_student_approval(
  p_student_id uuid,
  p_new_status public.student_approval_status,
  p_note text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_student public.student_profiles%ROWTYPE;
  v_actor_role text;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF p_new_status = 'pending' THEN
    RAISE EXCEPTION 'Cannot revert approval status back to pending via review';
  END IF;

  SELECT * INTO v_student
  FROM public.student_profiles
  WHERE id = p_student_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Student profile not found';
  END IF;

  IF public.is_developer_admin() THEN
    v_actor_role := 'developer_admin';
  ELSIF public.is_active_general_hoc() THEN
    v_actor_role := 'general_hoc';
  ELSIF public.is_active_department_hoc(v_student.department_id) THEN
    v_actor_role := 'department_hoc';
  ELSE
    RAISE EXCEPTION 'Insufficient privileges to review this student';
  END IF;

  PERFORM set_config('app.bypass_profile_guard', 'true', true);

  UPDATE public.student_profiles
  SET approval_status = p_new_status,
      reviewed_by = v_actor,
      reviewed_at = now(),
      rejection_reason = CASE WHEN p_new_status = 'rejected' THEN p_note ELSE NULL END
  WHERE id = p_student_id;

  INSERT INTO public.student_approval_history (
    student_id, previous_status, new_status, reviewer_id, reviewer_role, note
  ) VALUES (
    p_student_id, v_student.approval_status, p_new_status, v_actor, v_actor_role, p_note
  );

  INSERT INTO public.admin_audit_logs (
    actor_id, actor_role, action, target_table, target_id, details
  ) VALUES (
    v_actor,
    v_actor_role,
    'review_student_approval',
    'student_profiles',
    p_student_id::text,
    jsonb_build_object('previous_status', v_student.approval_status, 'new_status', p_new_status)
  );

  INSERT INTO public.notifications (
    recipient_id, notification_type, title, body, link_path
  ) VALUES (
    p_student_id,
    'approval_update',
    CASE
      WHEN p_new_status = 'approved' THEN 'Academic Account Approved'
      ELSE 'Academic Account Review Update'
    END,
    CASE
      WHEN p_new_status = 'approved' THEN 'Your LA''COSScED student profile has been verified and approved.'
      ELSE COALESCE('Your student verification was not approved: ' || p_note, 'Your student verification requires attention.')
    END,
    '/profile'
  );
END;
$$;

-- 11.2 Appoint HOC (Developer Admin ONLY; position must already be vacant)
CREATE OR REPLACE FUNCTION public.appoint_hoc(
  p_position_id uuid,
  p_student_id uuid,
  p_note text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_position public.leadership_positions%ROWTYPE;
  v_student public.student_profiles%ROWTYPE;
  v_appointment_id uuid;
BEGIN
  IF NOT public.is_developer_admin() THEN
    RAISE EXCEPTION 'Only the authorized website developer can appoint HOCs';
  END IF;

  SELECT * INTO v_position
  FROM public.leadership_positions
  WHERE id = p_position_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Leadership position not found';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.leadership_appointments
    WHERE position_id = p_position_id AND status = 'active'
  ) THEN
    RAISE EXCEPTION 'Position must be explicitly vacated or revoked before appointing a replacement';
  END IF;

  SELECT * INTO v_student
  FROM public.student_profiles
  WHERE id = p_student_id;

  IF NOT FOUND OR v_student.approval_status <> 'approved' THEN
    RAISE EXCEPTION 'Candidate must have an approved student profile';
  END IF;

  IF v_position.position_type = 'department_hoc'
     AND v_student.department_id <> v_position.department_id THEN
    RAISE EXCEPTION 'Department HOC candidate must belong to the target department';
  END IF;

  INSERT INTO public.leadership_appointments (
    position_id, holder_user_id, status, appointed_by, appointment_note
  ) VALUES (
    p_position_id, p_student_id, 'active', v_actor, p_note
  )
  RETURNING id INTO v_appointment_id;

  INSERT INTO public.admin_audit_logs (
    actor_id, actor_role, action, target_table, target_id, details
  ) VALUES (
    v_actor,
    'developer_admin',
    'appoint_hoc',
    'leadership_appointments',
    v_appointment_id::text,
    jsonb_build_object(
      'position_id', p_position_id,
      'position_type', v_position.position_type,
      'holder_user_id', p_student_id
    )
  );

  INSERT INTO public.notifications (
    recipient_id, notification_type, title, body, link_path
  ) VALUES (
    p_student_id,
    'leadership_change',
    'Leadership Appointment',
    'You have been appointed to: ' || v_position.title,
    '/profile'
  );

  RETURN v_appointment_id;
END;
$$;

-- 11.3 Vacate or Revoke HOC (Developer Admin ONLY)
CREATE OR REPLACE FUNCTION public.end_hoc_appointment(
  p_appointment_id uuid,
  p_end_status public.leadership_appointment_status,
  p_reason text DEFAULT NULL
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_appt public.leadership_appointments%ROWTYPE;
BEGIN
  IF NOT public.is_developer_admin() THEN
    RAISE EXCEPTION 'Only the authorized website developer can vacate or revoke HOC appointments';
  END IF;

  IF p_end_status NOT IN ('vacated', 'revoked') THEN
    RAISE EXCEPTION 'End status must be vacated or revoked';
  END IF;

  SELECT * INTO v_appt
  FROM public.leadership_appointments
  WHERE id = p_appointment_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Appointment record not found';
  END IF;

  IF v_appt.status <> 'active' THEN
    RAISE EXCEPTION 'Appointment is already inactive';
  END IF;

  UPDATE public.leadership_appointments
  SET status = p_end_status,
      ended_by = v_actor,
      ended_at = now(),
      end_reason = p_reason
  WHERE id = p_appointment_id;

  INSERT INTO public.admin_audit_logs (
    actor_id, actor_role, action, target_table, target_id, details
  ) VALUES (
    v_actor,
    'developer_admin',
    'end_hoc_appointment',
    'leadership_appointments',
    p_appointment_id::text,
    jsonb_build_object(
      'end_status', p_end_status,
      'holder_user_id', v_appt.holder_user_id,
      'reason', p_reason
    )
  );

  INSERT INTO public.notifications (
    recipient_id, notification_type, title, body, link_path
  ) VALUES (
    v_appt.holder_user_id,
    'leadership_change',
    'Leadership Appointment Ended',
    'Your HOC appointment status has been updated to: ' || p_end_status::text,
    '/profile'
  );
END;
$$;

-- 11.4 Privacy-Safe Community Post Creation RPC
-- Guarantees anonymous posts have NULL public_author_id while privately
-- recording authorship in community_post_identities, and blocks ordinary
-- students from creating official posts.
CREATE OR REPLACE FUNCTION public.create_community_post(
  p_post_kind public.community_post_kind,
  p_body text,
  p_title text DEFAULT NULL,
  p_department_id uuid DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_post_id uuid;
  v_role_label text;
  v_appt_id uuid;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF p_post_kind = 'anonymous' THEN
    IF NOT (public.is_approved_student() OR public.is_developer_admin()) THEN
      RAISE EXCEPTION 'Only approved students can create community posts';
    END IF;

    INSERT INTO public.community_posts (
      post_kind, title, body, department_id, public_author_id, official_role_label, official_appointment_id
    ) VALUES (
      'anonymous', p_title, p_body, p_department_id, NULL, NULL, NULL
    )
    RETURNING id INTO v_post_id;

  ELSIF p_post_kind = 'official' THEN
    IF public.is_developer_admin() THEN
      v_role_label := 'developer_admin';
      v_appt_id := NULL;
    ELSE
      SELECT
        lp.position_type::text,
        la.id
      INTO v_role_label, v_appt_id
      FROM public.leadership_appointments la
      JOIN public.leadership_positions lp ON lp.id = la.position_id
      JOIN public.student_profiles sp ON sp.id = la.holder_user_id
      WHERE la.holder_user_id = v_actor
        AND la.status = 'active'
        AND sp.approval_status = 'approved'
        AND (
          lp.position_type = 'general_hoc'
          OR (lp.position_type = 'department_hoc' AND (p_department_id IS NULL OR lp.department_id = p_department_id))
        )
      LIMIT 1;

      IF v_role_label IS NULL THEN
        RAISE EXCEPTION 'Only active HOCs or the website developer can create official posts';
      END IF;
    END IF;

    INSERT INTO public.community_posts (
      post_kind, title, body, department_id, public_author_id, official_role_label, official_appointment_id
    ) VALUES (
      'official', p_title, p_body, p_department_id, v_actor, v_role_label, v_appt_id
    )
    RETURNING id INTO v_post_id;
  END IF;

  INSERT INTO public.community_post_identities (post_id, author_id)
  VALUES (v_post_id, v_actor);

  RETURN v_post_id;
END;
$$;

-- 11.5 Privacy-Safe Community Comment / Reply RPC
CREATE OR REPLACE FUNCTION public.create_community_comment(
  p_post_id uuid,
  p_body text,
  p_parent_comment_id uuid DEFAULT NULL,
  p_is_anonymous boolean DEFAULT true
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_comment_id uuid;
  v_role_label text;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF NOT (public.is_approved_student() OR public.is_developer_admin()) THEN
    RAISE EXCEPTION 'Only approved students can comment';
  END IF;

  IF p_is_anonymous THEN
    INSERT INTO public.community_comments (
      post_id, parent_comment_id, is_anonymous, public_author_id, official_role_label, body
    ) VALUES (
      p_post_id, p_parent_comment_id, true, NULL, NULL, p_body
    )
    RETURNING id INTO v_comment_id;
  ELSE
    IF public.is_developer_admin() THEN
      v_role_label := 'developer_admin';
    ELSIF public.is_active_general_hoc() THEN
      v_role_label := 'general_hoc';
    ELSIF public.is_active_any_hoc() THEN
      v_role_label := 'department_hoc';
    ELSE
      RAISE EXCEPTION 'Ordinary students may only comment anonymously';
    END IF;

    INSERT INTO public.community_comments (
      post_id, parent_comment_id, is_anonymous, public_author_id, official_role_label, body
    ) VALUES (
      p_post_id, p_parent_comment_id, false, v_actor, v_role_label, p_body
    )
    RETURNING id INTO v_comment_id;
  END IF;

  INSERT INTO public.community_comment_identities (comment_id, author_id)
  VALUES (v_comment_id, v_actor);

  RETURN v_comment_id;
END;
$$;

-- Restrict RPC execute permissions explicitly
REVOKE ALL ON FUNCTION public.review_student_approval(uuid, public.student_approval_status, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.review_student_approval(uuid, public.student_approval_status, text) TO authenticated;

REVOKE ALL ON FUNCTION public.appoint_hoc(uuid, uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.appoint_hoc(uuid, uuid, text) TO authenticated;

REVOKE ALL ON FUNCTION public.end_hoc_appointment(uuid, public.leadership_appointment_status, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.end_hoc_appointment(uuid, public.leadership_appointment_status, text) TO authenticated;

REVOKE ALL ON FUNCTION public.create_community_post(public.community_post_kind, text, text, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_community_post(public.community_post_kind, text, text, uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.create_community_comment(uuid, text, uuid, boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_community_comment(uuid, text, uuid, boolean) TO authenticated;

-- ----------------------------------------------------------------------------
-- 12. ROW-LEVEL SECURITY (RLS) POLICIES
-- ----------------------------------------------------------------------------

-- 12.1 developer_admins: No direct client access; managed by service_role/SQL only
-- (RLS enabled with zero policies intentionally blocks all PostgREST reads/writes)

-- 12.2 cohorts
CREATE POLICY cohorts_select_authenticated
  ON public.cohorts FOR SELECT TO authenticated
  USING (true);

CREATE POLICY cohorts_write_developer_admin
  ON public.cohorts FOR ALL TO authenticated
  USING (public.is_developer_admin())
  WITH CHECK (public.is_developer_admin());

-- 12.3 departments
-- Active departments are visible to authenticated users (and anon only for active
-- registration dropdown if desired, or keep authenticated + active public lookup).
CREATE POLICY departments_select_active_public
  ON public.departments FOR SELECT TO anon, authenticated
  USING (is_active = true OR public.is_developer_admin());

CREATE POLICY departments_insert_developer_admin
  ON public.departments FOR INSERT TO authenticated
  WITH CHECK (public.is_developer_admin());

CREATE POLICY departments_update_developer_or_dept_hoc
  ON public.departments FOR UPDATE TO authenticated
  USING (public.is_developer_admin() OR public.is_active_department_hoc(id))
  WITH CHECK (public.is_developer_admin() OR public.is_active_department_hoc(id));

CREATE POLICY departments_delete_developer_admin
  ON public.departments FOR DELETE TO authenticated
  USING (public.is_developer_admin());

-- 12.4 student_profiles (never exposed to anon)
CREATE POLICY student_profiles_select_scoped
  ON public.student_profiles FOR SELECT TO authenticated
  USING (
    id = auth.uid()
    OR public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR public.is_active_department_hoc(department_id)
  );

CREATE POLICY student_profiles_insert_self
  ON public.student_profiles FOR INSERT TO authenticated
  WITH CHECK (
    id = auth.uid()
    AND academic_level = 100
    AND approval_status = 'pending'
  );

CREATE POLICY student_profiles_update_self_or_admin
  ON public.student_profiles FOR UPDATE TO authenticated
  USING (id = auth.uid() OR public.is_developer_admin())
  WITH CHECK (id = auth.uid() OR public.is_developer_admin());

-- 12.5 student_approval_history
CREATE POLICY student_approval_history_select_scoped
  ON public.student_approval_history FOR SELECT TO authenticated
  USING (
    student_id = auth.uid()
    OR public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR EXISTS (
      SELECT 1 FROM public.student_profiles sp
      WHERE sp.id = student_approval_history.student_id
        AND public.is_active_department_hoc(sp.department_id)
    )
  );

-- 12.6 leadership_positions & leadership_appointments
CREATE POLICY leadership_positions_select_authenticated
  ON public.leadership_positions FOR SELECT TO authenticated
  USING (true);

CREATE POLICY leadership_positions_write_developer_admin
  ON public.leadership_positions FOR ALL TO authenticated
  USING (public.is_developer_admin())
  WITH CHECK (public.is_developer_admin());

CREATE POLICY leadership_appointments_select_authenticated
  ON public.leadership_appointments FOR SELECT TO authenticated
  USING (true);

-- Direct client writes to leadership_appointments blocked; use appoint_hoc / end_hoc_appointment RPCs

-- 12.7 community_posts & private identities
CREATE POLICY community_posts_select_approved_or_admin
  ON public.community_posts FOR SELECT TO authenticated
  USING (
    is_deleted = false
    AND (public.is_approved_student() OR public.is_developer_admin())
  );

-- Note: Inserts go through create_community_post() RPC so private authorship
-- is atomically isolated from student-facing columns.
CREATE POLICY community_posts_update_owner_or_admin
  ON public.community_posts FOR UPDATE TO authenticated
  USING (public.is_post_owner(id) OR public.is_developer_admin())
  WITH CHECK (public.is_post_owner(id) OR public.is_developer_admin());

CREATE POLICY community_posts_delete_owner_or_admin
  ON public.community_posts FOR DELETE TO authenticated
  USING (public.is_post_owner(id) OR public.is_developer_admin());

-- Private identities: ONLY Developer Admin can inspect anonymous authorship
CREATE POLICY community_post_identities_select_developer_only
  ON public.community_post_identities FOR SELECT TO authenticated
  USING (public.is_developer_admin());

-- 12.8 community_post_media
CREATE POLICY community_post_media_select_approved
  ON public.community_post_media FOR SELECT TO authenticated
  USING (
    (public.is_approved_student() OR public.is_developer_admin())
    AND EXISTS (
      SELECT 1 FROM public.community_posts cp
      WHERE cp.id = community_post_media.post_id
        AND cp.is_deleted = false
    )
  );

CREATE POLICY community_post_media_insert_post_owner
  ON public.community_post_media FOR INSERT TO authenticated
  WITH CHECK (
    (public.is_post_owner(post_id) OR public.is_developer_admin())
    AND (public.is_approved_student() OR public.is_developer_admin())
  );

CREATE POLICY community_post_media_delete_post_owner
  ON public.community_post_media FOR DELETE TO authenticated
  USING (public.is_post_owner(post_id) OR public.is_developer_admin());

-- 12.9 community_post_likes (individual user_ids visible only to self or admin)
CREATE POLICY community_post_likes_select_own_or_admin
  ON public.community_post_likes FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_developer_admin());

CREATE POLICY community_post_likes_insert_approved
  ON public.community_post_likes FOR INSERT TO authenticated
  WITH CHECK (
    user_id = auth.uid()
    AND (public.is_approved_student() OR public.is_developer_admin())
  );

CREATE POLICY community_post_likes_delete_own
  ON public.community_post_likes FOR DELETE TO authenticated
  USING (user_id = auth.uid());

-- 12.10 community_comments & private identities
CREATE POLICY community_comments_select_approved
  ON public.community_comments FOR SELECT TO authenticated
  USING (
    is_deleted = false
    AND (public.is_approved_student() OR public.is_developer_admin())
  );

CREATE POLICY community_comments_update_owner_or_admin
  ON public.community_comments FOR UPDATE TO authenticated
  USING (public.is_comment_owner(id) OR public.is_developer_admin())
  WITH CHECK (public.is_comment_owner(id) OR public.is_developer_admin());

CREATE POLICY community_comments_delete_owner_or_admin
  ON public.community_comments FOR DELETE TO authenticated
  USING (public.is_comment_owner(id) OR public.is_developer_admin());

CREATE POLICY community_comment_identities_select_developer_only
  ON public.community_comment_identities FOR SELECT TO authenticated
  USING (public.is_developer_admin());

-- 12.11 timetables & timetable_versions (private academic access)
CREATE POLICY timetables_select_scoped
  ON public.timetables FOR SELECT TO authenticated
  USING (
    public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR (
      is_active = true
      AND public.is_approved_student()
      AND (
        access_scope = 'cohort_approved'
        OR department_id IS NULL
        OR department_id = public.current_student_department_id()
      )
    )
  );

CREATE POLICY timetables_write_authorized
  ON public.timetables FOR ALL TO authenticated
  USING (
    public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR (department_id IS NOT NULL AND public.is_active_department_hoc(department_id))
  )
  WITH CHECK (
    public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR (department_id IS NOT NULL AND public.is_active_department_hoc(department_id))
  );

CREATE POLICY timetable_versions_select_scoped
  ON public.timetable_versions FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.timetables t
      WHERE t.id = timetable_versions.timetable_id
        AND (
          public.is_developer_admin()
          OR public.is_active_general_hoc()
          OR (
            t.is_active = true
            AND public.is_approved_student()
            AND (
              t.access_scope = 'cohort_approved'
              OR t.department_id IS NULL
              OR t.department_id = public.current_student_department_id()
            )
          )
        )
    )
  );

CREATE POLICY timetable_versions_write_authorized
  ON public.timetable_versions FOR ALL TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.timetables t
      WHERE t.id = timetable_versions.timetable_id
        AND (
          public.is_developer_admin()
          OR public.is_active_general_hoc()
          OR (t.department_id IS NOT NULL AND public.is_active_department_hoc(t.department_id))
        )
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.timetables t
      WHERE t.id = timetable_versions.timetable_id
        AND (
          public.is_developer_admin()
          OR public.is_active_general_hoc()
          OR (t.department_id IS NOT NULL AND public.is_active_department_hoc(t.department_id))
        )
    )
  );

-- 12.12 academic_resources (department-scoped; no unrestricted public access)
CREATE POLICY academic_resources_select_scoped
  ON public.academic_resources FOR SELECT TO authenticated
  USING (
    public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR (
      is_published = true
      AND public.is_approved_student()
      AND (
        access_scope = 'cohort_approved'
        OR department_id = public.current_student_department_id()
      )
    )
  );

CREATE POLICY academic_resources_write_authorized
  ON public.academic_resources FOR ALL TO authenticated
  USING (
    public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR public.is_active_department_hoc(department_id)
  )
  WITH CHECK (
    public.is_developer_admin()
    OR public.is_active_general_hoc()
    OR public.is_active_department_hoc(department_id)
  );

-- 12.13 notifications, notification_preferences, push_subscriptions
CREATE POLICY notifications_select_own
  ON public.notifications FOR SELECT TO authenticated
  USING (recipient_id = auth.uid() OR public.is_developer_admin());

CREATE POLICY notifications_update_own_read_status
  ON public.notifications FOR UPDATE TO authenticated
  USING (recipient_id = auth.uid())
  WITH CHECK (recipient_id = auth.uid());

CREATE POLICY notification_preferences_own
  ON public.notification_preferences FOR ALL TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

CREATE POLICY push_subscriptions_own
  ON public.push_subscriptions FOR ALL TO authenticated
  USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());

-- 12.14 admin_audit_logs (append-only via SECURITY DEFINER functions; readable only by developer admin)
CREATE POLICY admin_audit_logs_select_developer_only
  ON public.admin_audit_logs FOR SELECT TO authenticated
  USING (public.is_developer_admin());

COMMIT;
