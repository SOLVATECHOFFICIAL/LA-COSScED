-- ============================================================================
-- LA'COSScED — Stage 2 Initial Database Architecture & Row-Level Security
-- Migration: supabase/migrations/0001_initial_schema.sql
--
-- IMPORTANT:
--   - Review this file carefully before applying to your Supabase project.
--   - Do NOT store secret keys or service_role credentials in client code.
--   - Storage buckets (`academic-files` and `community-media`) must be kept
--     PRIVATE (`public = false`); never issue permanent public URLs for
--     private academic PDFs or community media.
--   - After applying this migration, bootstrap your first Developer Admin row
--     manually in the Supabase SQL Editor (see setup instructions).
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
SET search_path = public, pg_temp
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
-- confer Website Developer Administrator privileges. Client JWT metadata or
-- email addresses are NEVER trusted for privilege checks.
CREATE TABLE public.developer_admins (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  label text NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  granted_at timestamptz NOT NULL DEFAULT now(),
  notes text
);

ALTER TABLE public.developer_admins ENABLE ROW LEVEL SECURITY;

-- ----------------------------------------------------------------------------
-- 3. SHARED COHORT, COHORT ADVANCEMENT HISTORY & DEPARTMENTS
-- ----------------------------------------------------------------------------
CREATE TABLE public.cohorts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL UNIQUE,
  academic_year text NOT NULL,
  current_level smallint NOT NULL DEFAULT 100 CHECK (current_level IN (100, 200, 300, 400)),
  is_current boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Enforce at most one current shared COSScED cohort at any point in time
CREATE UNIQUE INDEX uq_cohorts_single_current
  ON public.cohorts (is_current)
  WHERE is_current = true;

CREATE TRIGGER trg_cohorts_updated_at
  BEFORE UPDATE ON public.cohorts
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.cohorts ENABLE ROW LEVEL SECURITY;

-- Immutable audit trail of collective cohort level advancements (100 -> 200 -> 300 -> 400)
CREATE TABLE public.cohort_advancement_history (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  cohort_id uuid NOT NULL REFERENCES public.cohorts(id) ON DELETE RESTRICT,
  previous_level smallint NOT NULL CHECK (previous_level IN (100, 200, 300)),
  new_level smallint NOT NULL CHECK (new_level IN (200, 300, 400) AND new_level = previous_level + 100),
  affected_students_count integer NOT NULL CHECK (affected_students_count >= 0),
  actor_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  notes text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_cohort_advancement_history_cohort
  ON public.cohort_advancement_history (cohort_id, created_at DESC);

ALTER TABLE public.cohort_advancement_history ENABLE ROW LEVEL SECURITY;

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

CREATE UNIQUE INDEX uq_student_profiles_email_lower
  ON public.student_profiles (lower(email));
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

-- True for pending OR approved registered students (never rejected users)
CREATE OR REPLACE FUNCTION public.is_active_community_student()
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
      AND sp.approval_status IN ('pending', 'approved')
  );
$$;

-- True ONLY for academically approved students (gates private academic resources)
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

CREATE OR REPLACE FUNCTION public.current_student_cohort_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT sp.cohort_id
  FROM public.student_profiles sp
  WHERE sp.id = auth.uid()
    AND sp.approval_status = 'approved';
$$;

CREATE OR REPLACE FUNCTION public.current_student_academic_level()
RETURNS smallint
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
  SELECT sp.academic_level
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

-- Cohort update guard: current_level can ONLY be changed via advance_current_cohort()
CREATE OR REPLACE FUNCTION public.guard_cohort_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
BEGIN
  IF NEW.current_level IS DISTINCT FROM OLD.current_level THEN
    IF current_setting('app.allow_cohort_advance', true) IS DISTINCT FROM 'true'
       OR NOT public.is_developer_admin() THEN
      RAISE EXCEPTION 'Cohort level can only be modified through advance_current_cohort()';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_cohort_update
  BEFORE UPDATE ON public.cohorts
  FOR EACH ROW EXECUTE FUNCTION public.guard_cohort_update();

-- Department update guard: HOCs may only confirm their own department assignment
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
  ELSIF NEW.hoc_confirmed_by IS DISTINCT FROM OLD.hoc_confirmed_by
        OR NEW.hoc_confirmed_at IS DISTINCT FROM OLD.hoc_confirmed_at THEN
    RAISE EXCEPTION 'Cannot manually alter confirmation metadata';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_department_update
  BEFORE UPDATE ON public.departments
  FOR EACH ROW EXECUTE FUNCTION public.guard_department_update();

-- Student profile insert guard:
--   - Binds id to auth.uid() (for student registrations)
--   - Requires confirmed auth.users email (email_confirmed_at IS NOT NULL)
--   - Derives and verifies email strictly from auth.users.email
--   - Ignores client-supplied cohort_id and academic_level; assigns active cohort
--     and that cohort's current_level (starting at 100, or 200/300/400 if advanced)
--   - Forces approval_status = 'pending'
--   - Requires an active department
CREATE OR REPLACE FUNCTION public.guard_student_profile_insert()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_auth_email text;
  v_email_confirmed_at timestamptz;
  v_current_cohort_id uuid;
  v_current_level smallint;
  v_dept_active boolean;
BEGIN
  IF NOT public.is_developer_admin() AND NEW.id <> auth.uid() THEN
    RAISE EXCEPTION 'Cannot create profile for another user';
  END IF;

  -- Always derive authoritative email and confirmation status from auth.users
  SELECT au.email, au.email_confirmed_at
  INTO v_auth_email, v_email_confirmed_at
  FROM auth.users au
  WHERE au.id = NEW.id;

  IF v_auth_email IS NULL OR char_length(trim(v_auth_email)) = 0 THEN
    RAISE EXCEPTION 'Authenticated auth.users email is required before creating a student profile';
  END IF;

  IF v_email_confirmed_at IS NULL THEN
    RAISE EXCEPTION 'Email address must be confirmed before creating a student profile';
  END IF;

  IF NEW.email IS NOT NULL
     AND char_length(trim(NEW.email)) > 0
     AND lower(trim(NEW.email)) <> lower(trim(v_auth_email)) THEN
    RAISE EXCEPTION 'Student profile email must match the verified auth.users email';
  END IF;

  NEW.email := lower(trim(v_auth_email));

  -- Retrieve the active current cohort with FOR SHARE to serialize cleanly
  -- against concurrent advance_current_cohort() transactions
  SELECT c.id, c.current_level
  INTO v_current_cohort_id, v_current_level
  FROM public.cohorts c
  WHERE c.is_current = true
  LIMIT 1
  FOR SHARE;

  IF v_current_cohort_id IS NULL THEN
    RAISE EXCEPTION 'No active COSScED cohort is currently configured';
  END IF;

  -- Ignore client-supplied cohort_id and academic_level; inherit from active cohort
  NEW.cohort_id := v_current_cohort_id;
  NEW.academic_level := v_current_level;
  NEW.approval_status := 'pending';
  NEW.reviewed_by := NULL;
  NEW.reviewed_at := NULL;
  NEW.rejection_reason := NULL;

  -- Require an active department
  SELECT d.is_active INTO v_dept_active
  FROM public.departments d
  WHERE d.id = NEW.department_id;

  IF COALESCE(v_dept_active, false) = false THEN
    RAISE EXCEPTION 'Selected department is not active for registration';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_student_profile_insert
  BEFORE INSERT ON public.student_profiles
  FOR EACH ROW EXECUTE FUNCTION public.guard_student_profile_insert();

-- Student profile update guard:
--   - Protects academic_level, cohort_id, approval_status, email, and review fields
--   - Allows narrowly scoped internal overrides ONLY for:
--     1) review_student_approval() via app.allow_approval_update
--     2) advance_current_cohort() via app.allow_cohort_advance + is_developer_admin()
--     3) Developer Admin direct admin changes (except academic_level must step cleanly)
CREATE OR REPLACE FUNCTION public.guard_student_profile_update()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_allow_approval boolean := current_setting('app.allow_approval_update', true) = 'true';
  v_allow_advance boolean := (
    current_setting('app.allow_cohort_advance', true) = 'true'
    AND public.is_developer_admin()
  );
BEGIN
  IF v_allow_advance THEN
    -- Narrowly scoped: cohort advancement may ONLY step academic_level by +100 up to 400
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.email IS DISTINCT FROM OLD.email
       OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
       OR NEW.department_id IS DISTINCT FROM OLD.department_id
       OR NEW.approval_status IS DISTINCT FROM OLD.approval_status
       OR NEW.reviewed_by IS DISTINCT FROM OLD.reviewed_by
       OR NEW.reviewed_at IS DISTINCT FROM OLD.reviewed_at
       OR NEW.rejection_reason IS DISTINCT FROM OLD.rejection_reason THEN
      RAISE EXCEPTION 'Cohort advancement cannot alter non-level profile fields';
    END IF;

    IF NEW.academic_level IS DISTINCT FROM (OLD.academic_level + 100)
       OR NEW.academic_level > 400 THEN
      RAISE EXCEPTION 'Cohort advancement must progress one level at a time up to 400';
    END IF;

    RETURN NEW;
  END IF;

  IF v_allow_approval THEN
    -- Narrowly scoped: approval review may ONLY alter approval metadata
    IF NEW.id IS DISTINCT FROM OLD.id
       OR NEW.email IS DISTINCT FROM OLD.email
       OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
       OR NEW.department_id IS DISTINCT FROM OLD.department_id
       OR NEW.academic_level IS DISTINCT FROM OLD.academic_level THEN
      RAISE EXCEPTION 'Approval review cannot alter academic level, cohort, or department';
    END IF;
    RETURN NEW;
  END IF;

  IF public.is_developer_admin() THEN
    -- Even developer admins advance student levels collectively via advance_current_cohort()
    IF NEW.academic_level IS DISTINCT FROM OLD.academic_level THEN
      RAISE EXCEPTION 'Academic level must be advanced collectively using advance_current_cohort()';
    END IF;
    RETURN NEW;
  END IF;

  -- Ordinary students (and HOCs updating their own profile) cannot mutate protected fields
  IF NEW.id IS DISTINCT FROM OLD.id
     OR NEW.approval_status IS DISTINCT FROM OLD.approval_status
     OR NEW.reviewed_by IS DISTINCT FROM OLD.reviewed_by
     OR NEW.reviewed_at IS DISTINCT FROM OLD.reviewed_at
     OR NEW.rejection_reason IS DISTINCT FROM OLD.rejection_reason
     OR NEW.academic_level IS DISTINCT FROM OLD.academic_level
     OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
     OR NEW.email IS DISTINCT FROM OLD.email THEN
    RAISE EXCEPTION 'Students cannot modify protected academic, email, or approval fields';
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
-- ANONYMITY ARCHITECTURE:
--   - `post_kind = 'anonymous'` ALWAYS has `public_author_id IS NULL`.
--   - Real authorship lives exclusively in `community_post_identities`, which
--     ordinary students (pending or approved) CANNOT query.
--   - `post_kind = 'official'` permanently preserves `public_author_id`,
--     `official_role_label`, and `official_appointment_id` so historical
--     authorship remains intact even after an HOC is vacated or revoked.
CREATE TABLE public.community_posts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  post_kind public.community_post_kind NOT NULL,
  title text,
  body text NOT NULL CHECK (char_length(trim(body)) > 0),
  department_id uuid REFERENCES public.departments(id) ON DELETE SET NULL,
  public_author_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  public_author_name text,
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
      AND department_id IS NULL
      AND public_author_id IS NULL
      AND public_author_name IS NULL
      AND official_role_label IS NULL
      AND official_appointment_id IS NULL)
    OR
    (post_kind = 'official'
      AND public_author_id IS NOT NULL
      AND public_author_name IS NOT NULL
      AND official_role_label IS NOT NULL)
  ),
  CONSTRAINT chk_post_role_appointment_consistency CHECK (
    (official_role_label IN ('general_hoc', 'department_hoc') AND official_appointment_id IS NOT NULL)
    OR (
      official_role_label IS DISTINCT FROM 'general_hoc'
      AND official_role_label IS DISTINCT FROM 'department_hoc'
      AND official_appointment_id IS NULL
    )
  ),
  CONSTRAINT chk_dept_hoc_official_post_requires_department CHECK (
    official_role_label IS DISTINCT FROM 'department_hoc' OR department_id IS NOT NULL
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

-- Post media: strictly max 4 images per post in private bucket `community-media`
CREATE TABLE public.community_post_media (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id uuid NOT NULL REFERENCES public.community_posts(id) ON DELETE CASCADE,
  storage_bucket text NOT NULL DEFAULT 'community-media' CHECK (storage_bucket = 'community-media'),
  storage_path text NOT NULL CHECK (
    char_length(trim(storage_path)) > 0
    AND storage_path !~ '^https?://'
    AND position('..' in storage_path) = 0
  ),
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
SET search_path = public, pg_temp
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
  public_author_name text,
  official_role_label text CHECK (
    official_role_label IN ('verified_student', 'general_hoc', 'department_hoc', 'developer_admin')
  ),
  official_appointment_id uuid REFERENCES public.leadership_appointments(id) ON DELETE SET NULL,
  body text NOT NULL CHECK (char_length(trim(body)) > 0),
  is_deleted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_comment_anonymity_integrity CHECK (
    (is_anonymous = true
      AND public_author_id IS NULL
      AND public_author_name IS NULL
      AND official_role_label IS NULL
      AND official_appointment_id IS NULL)
    OR
    (is_anonymous = false
      AND public_author_id IS NOT NULL
      AND public_author_name IS NOT NULL
      AND official_role_label IS NOT NULL)
  ),
  CONSTRAINT chk_comment_role_appointment_consistency CHECK (
    (official_role_label IN ('general_hoc', 'department_hoc') AND official_appointment_id IS NOT NULL)
    OR (
      official_role_label IS DISTINCT FROM 'general_hoc'
      AND official_role_label IS DISTINCT FROM 'department_hoc'
      AND official_appointment_id IS NULL
    )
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
  ELSIF TG_OP = 'UPDATE' AND OLD.is_deleted = true AND NEW.is_deleted = false THEN
    UPDATE public.community_posts SET comment_count = comment_count + 1 WHERE id = NEW.post_id;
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

  IF OLD.is_deleted = true AND NEW.is_deleted = false THEN
    RAISE EXCEPTION 'Cannot restore a deleted community post';
  END IF;

  IF NEW.post_kind IS DISTINCT FROM OLD.post_kind
     OR NEW.department_id IS DISTINCT FROM OLD.department_id
     OR NEW.public_author_id IS DISTINCT FROM OLD.public_author_id
     OR NEW.public_author_name IS DISTINCT FROM OLD.public_author_name
     OR NEW.official_role_label IS DISTINCT FROM OLD.official_role_label
     OR NEW.official_appointment_id IS DISTINCT FROM OLD.official_appointment_id
     OR NEW.like_count IS DISTINCT FROM OLD.like_count
     OR NEW.comment_count IS DISTINCT FROM OLD.comment_count THEN
    RAISE EXCEPTION 'Cannot alter post authorship, classification, department scope, or counters';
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

  IF OLD.is_deleted = true AND NEW.is_deleted = false THEN
    RAISE EXCEPTION 'Cannot restore a deleted community comment';
  END IF;

  IF NEW.post_id IS DISTINCT FROM OLD.post_id
     OR NEW.parent_comment_id IS DISTINCT FROM OLD.parent_comment_id
     OR NEW.is_anonymous IS DISTINCT FROM OLD.is_anonymous
     OR NEW.public_author_id IS DISTINCT FROM OLD.public_author_id
     OR NEW.public_author_name IS DISTINCT FROM OLD.public_author_name
     OR NEW.official_role_label IS DISTINCT FROM OLD.official_role_label
     OR NEW.official_appointment_id IS DISTINCT FROM OLD.official_appointment_id THEN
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
-- 8. ACADEMIC RESOURCES & TIMETABLES WITH VERSION HISTORY (PRIVATE STORAGE)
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
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_timetable_dept_scope CHECK (
    access_scope = 'cohort_approved'
    OR (access_scope = 'department_approved' AND department_id IS NOT NULL)
  )
);

CREATE INDEX idx_timetables_scope
  ON public.timetables (cohort_id, department_id, academic_level, timetable_kind, is_active);

CREATE TRIGGER trg_timetables_updated_at
  BEFORE UPDATE ON public.timetables
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.timetables ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.timetable_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  timetable_id uuid NOT NULL REFERENCES public.timetables(id) ON DELETE CASCADE,
  version_number integer NOT NULL CHECK (version_number >= 1),
  change_summary text,
  storage_bucket text NOT NULL DEFAULT 'academic-files' CHECK (storage_bucket = 'academic-files'),
  storage_path text NOT NULL CHECK (
    char_length(trim(storage_path)) > 0
    AND storage_path !~ '^https?://'
    AND position('..' in storage_path) = 0
  ),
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
  department_id uuid REFERENCES public.departments(id) ON DELETE RESTRICT,
  cohort_id uuid NOT NULL REFERENCES public.cohorts(id) ON DELETE RESTRICT,
  academic_level smallint NOT NULL CHECK (academic_level IN (100, 200, 300, 400)),
  resource_kind public.academic_resource_kind NOT NULL,
  course_code text,
  title text NOT NULL,
  description text,
  due_at timestamptz,
  storage_bucket text NOT NULL DEFAULT 'academic-files' CHECK (storage_bucket = 'academic-files'),
  storage_path text NOT NULL CHECK (
    char_length(trim(storage_path)) > 0
    AND storage_path !~ '^https?://'
    AND position('..' in storage_path) = 0
  ),
  file_name text NOT NULL,
  mime_type text NOT NULL,
  file_size_bytes bigint NOT NULL CHECK (file_size_bytes > 0),
  access_scope public.resource_access_scope NOT NULL DEFAULT 'department_approved',
  is_published boolean NOT NULL DEFAULT true,
  uploaded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT chk_academic_resource_dept_scope CHECK (
    access_scope = 'cohort_approved'
    OR (access_scope = 'department_approved' AND department_id IS NOT NULL)
  )
);

CREATE INDEX idx_academic_resources_dept_level
  ON public.academic_resources (cohort_id, department_id, academic_level, is_published, created_at DESC);

CREATE TRIGGER trg_academic_resources_updated_at
  BEFORE UPDATE ON public.academic_resources
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.academic_resources ENABLE ROW LEVEL SECURITY;

-- Enforce uploader/creator identity and strict departmental authority scope
-- on all academic writes. General HOC has ZERO write privileges here.
CREATE OR REPLACE FUNCTION public.guard_academic_write_actor()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_current_cohort_id uuid;
  v_current_level smallint;
  v_parent_dept_id uuid;
  v_parent_scope public.resource_access_scope;
BEGIN
  IF public.is_developer_admin() THEN
    RETURN NEW;
  END IF;

  IF TG_TABLE_NAME = 'timetables' THEN
    IF TG_OP = 'INSERT' THEN
      NEW.created_by := auth.uid();

      IF NEW.department_id IS NULL OR NOT public.is_active_department_hoc(NEW.department_id) THEN
        RAISE EXCEPTION 'Only an active departmental HOC can create timetables for their department';
      END IF;

      IF NEW.access_scope IS DISTINCT FROM 'department_approved' THEN
        RAISE EXCEPTION 'Departmental HOCs can only create department_approved timetables';
      END IF;

      SELECT c.id, c.current_level
      INTO v_current_cohort_id, v_current_level
      FROM public.cohorts c
      WHERE c.is_current = true
      LIMIT 1;

      IF v_current_cohort_id IS NULL THEN
        RAISE EXCEPTION 'No active COSScED cohort is currently configured';
      END IF;

      IF NEW.cohort_id IS DISTINCT FROM v_current_cohort_id
         OR NEW.academic_level IS DISTINCT FROM v_current_level THEN
        RAISE EXCEPTION 'Departmental HOCs can only create timetables for the active cohort and current academic level';
      END IF;
    ELSIF TG_OP = 'UPDATE' THEN
      IF NEW.created_by IS DISTINCT FROM OLD.created_by
         OR NEW.department_id IS DISTINCT FROM OLD.department_id
         OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
         OR NEW.academic_level IS DISTINCT FROM OLD.academic_level
         OR NEW.access_scope IS DISTINCT FROM OLD.access_scope THEN
        RAISE EXCEPTION 'Departmental HOC cannot change timetable ownership, department, cohort, academic level, or access scope';
      END IF;
    END IF;

  ELSIF TG_TABLE_NAME = 'academic_resources' THEN
    IF TG_OP = 'INSERT' THEN
      NEW.uploaded_by := auth.uid();

      IF NEW.department_id IS NULL OR NOT public.is_active_department_hoc(NEW.department_id) THEN
        RAISE EXCEPTION 'Only an active departmental HOC can upload resources for their department';
      END IF;

      IF NEW.access_scope IS DISTINCT FROM 'department_approved' THEN
        RAISE EXCEPTION 'Departmental HOCs can only upload department_approved academic resources';
      END IF;

      SELECT c.id, c.current_level
      INTO v_current_cohort_id, v_current_level
      FROM public.cohorts c
      WHERE c.is_current = true
      LIMIT 1;

      IF v_current_cohort_id IS NULL THEN
        RAISE EXCEPTION 'No active COSScED cohort is currently configured';
      END IF;

      IF NEW.cohort_id IS DISTINCT FROM v_current_cohort_id
         OR NEW.academic_level IS DISTINCT FROM v_current_level THEN
        RAISE EXCEPTION 'Departmental HOCs can only upload academic resources for the active cohort and current academic level';
      END IF;
    ELSIF TG_OP = 'UPDATE' THEN
      IF NEW.uploaded_by IS DISTINCT FROM OLD.uploaded_by
         OR NEW.department_id IS DISTINCT FROM OLD.department_id
         OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
         OR NEW.academic_level IS DISTINCT FROM OLD.academic_level
         OR NEW.access_scope IS DISTINCT FROM OLD.access_scope THEN
        RAISE EXCEPTION 'Departmental HOC cannot change resource ownership, department, cohort, academic level, or access scope';
      END IF;
    END IF;

  ELSIF TG_TABLE_NAME = 'timetable_versions' THEN
    IF TG_OP = 'INSERT' THEN
      NEW.uploaded_by := auth.uid();

      SELECT t.department_id, t.access_scope
      INTO v_parent_dept_id, v_parent_scope
      FROM public.timetables t
      WHERE t.id = NEW.timetable_id;

      IF v_parent_dept_id IS NULL
         OR v_parent_scope IS DISTINCT FROM 'department_approved'
         OR NOT public.is_active_department_hoc(v_parent_dept_id) THEN
        RAISE EXCEPTION 'Only an active departmental HOC can upload versions for their department timetable';
      END IF;
    ELSIF TG_OP = 'UPDATE' THEN
      IF NEW.uploaded_by IS DISTINCT FROM OLD.uploaded_by
         OR NEW.timetable_id IS DISTINCT FROM OLD.timetable_id THEN
        RAISE EXCEPTION 'Departmental HOC cannot change timetable version ownership or parent timetable';
      END IF;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_guard_timetables_actor
  BEFORE INSERT OR UPDATE ON public.timetables
  FOR EACH ROW EXECUTE FUNCTION public.guard_academic_write_actor();

CREATE TRIGGER trg_guard_timetable_versions_actor
  BEFORE INSERT OR UPDATE ON public.timetable_versions
  FOR EACH ROW EXECUTE FUNCTION public.guard_academic_write_actor();

CREATE TRIGGER trg_guard_academic_resources_actor
  BEFORE INSERT OR UPDATE ON public.academic_resources
  FOR EACH ROW EXECUTE FUNCTION public.guard_academic_write_actor();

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
      'cohort_advancement',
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

  PERFORM set_config('app.allow_approval_update', 'true', true);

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

-- 11.2 Shared Cohort Advancement (Developer Admin ONLY, Atomic Collective Step)
-- Advances the single shared current cohort: 100 -> 200 -> 300 -> 400.
-- Locks the cohort row FOR UPDATE to prevent concurrent or duplicate runs,
-- prevents level skipping or advancing past 400, rejects partial advancement,
-- and logs immutable history in cohort_advancement_history + admin_audit_logs.
CREATE OR REPLACE FUNCTION public.advance_current_cohort(
  p_notes text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_cohort public.cohorts%ROWTYPE;
  v_previous_level smallint;
  v_next_level smallint;
  v_inconsistent_count integer;
  v_updated_count integer;
  v_history_id uuid;
BEGIN
  IF v_actor IS NULL OR NOT public.is_developer_admin() THEN
    RAISE EXCEPTION 'Only an authorized website developer can advance the shared cohort';
  END IF;

  -- Lock the current cohort row for the duration of this transaction
  SELECT * INTO v_cohort
  FROM public.cohorts
  WHERE is_current = true
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'No active current cohort found';
  END IF;

  v_previous_level := v_cohort.current_level;

  IF v_previous_level >= 400 THEN
    RAISE EXCEPTION 'Current cohort is already at the maximum academic level (400)';
  END IF;

  IF v_previous_level NOT IN (100, 200, 300) THEN
    RAISE EXCEPTION 'Invalid current cohort level: %', v_previous_level;
  END IF;

  v_next_level := v_previous_level + 100;

  -- Prevent partial advancement: ensure no eligible student is out of sync with cohort level
  SELECT COUNT(*) INTO v_inconsistent_count
  FROM public.student_profiles sp
  WHERE sp.cohort_id = v_cohort.id
    AND sp.approval_status IN ('pending', 'approved')
    AND sp.academic_level <> v_previous_level;

  IF v_inconsistent_count > 0 THEN
    RAISE EXCEPTION 'Cannot advance cohort: % eligible student(s) are not at level %', v_inconsistent_count, v_previous_level;
  END IF;

  -- Narrowly scoped transaction-local bypasses checked alongside is_developer_admin()
  PERFORM set_config('app.allow_cohort_advance', 'true', true);

  UPDATE public.cohorts
  SET current_level = v_next_level
  WHERE id = v_cohort.id;

  -- Collective atomic advancement for every eligible (pending or approved) student in the cohort
  UPDATE public.student_profiles
  SET academic_level = v_next_level
  WHERE cohort_id = v_cohort.id
    AND approval_status IN ('pending', 'approved');

  GET DIAGNOSTICS v_updated_count = ROW_COUNT;

  INSERT INTO public.cohort_advancement_history (
    cohort_id, previous_level, new_level, affected_students_count, actor_id, notes
  ) VALUES (
    v_cohort.id, v_previous_level, v_next_level, v_updated_count, v_actor, p_notes
  )
  RETURNING id INTO v_history_id;

  INSERT INTO public.admin_audit_logs (
    actor_id, actor_role, action, target_table, target_id, details
  ) VALUES (
    v_actor,
    'developer_admin',
    'advance_current_cohort',
    'cohorts',
    v_cohort.id::text,
    jsonb_build_object(
      'history_id', v_history_id,
      'previous_level', v_previous_level,
      'new_level', v_next_level,
      'affected_students_count', v_updated_count
    )
  );

  INSERT INTO public.notifications (
    recipient_id, notification_type, title, body, link_path, metadata
  )
  SELECT
    sp.id,
    'cohort_advancement',
    'Cohort Academic Level Updated',
    format('The %s cohort has advanced from %s Level to %s Level.', v_cohort.name, v_previous_level, v_next_level),
    '/profile',
    jsonb_build_object('previous_level', v_previous_level, 'new_level', v_next_level)
  FROM public.student_profiles sp
  WHERE sp.cohort_id = v_cohort.id
    AND sp.approval_status IN ('pending', 'approved');

  RETURN v_history_id;
END;
$$;

-- 11.3 Appoint HOC (Developer Admin ONLY; position must already be vacant)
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

-- 11.4 Vacate or Revoke HOC (Developer Admin ONLY)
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

-- 11.5 Privacy-Safe Community Post Creation RPC
-- - Pending & approved students may create anonymous posts ONLY in the shared
--   anonymous feed (department_id is unconditionally forced to NULL).
-- - Departmental HOCs may publish official posts ONLY within their own department
--   (p_department_id IS NOT NULL and matches their active appointment).
-- - General HOC may publish college-wide official posts (or department-scoped).
-- - Website Developer may publish platform-wide official announcements.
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
  v_author_name text;
  v_appt_id uuid;
  v_dept_id uuid;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF p_post_kind = 'anonymous' THEN
    IF NOT (public.is_active_community_student() OR public.is_developer_admin()) THEN
      RAISE EXCEPTION 'Only registered active students can create anonymous community posts';
    END IF;

    -- Shared anonymous feed: ignore any client-supplied department_id and force NULL
    INSERT INTO public.community_posts (
      post_kind, title, body, department_id, public_author_id, public_author_name, official_role_label, official_appointment_id
    ) VALUES (
      'anonymous', p_title, p_body, NULL, NULL, NULL, NULL, NULL
    )
    RETURNING id INTO v_post_id;

  ELSIF p_post_kind = 'official' THEN
    IF public.is_developer_admin() THEN
      SELECT da.label INTO v_author_name
      FROM public.developer_admins da
      WHERE da.user_id = v_actor
        AND da.is_active = true
      LIMIT 1;

      v_role_label := 'developer_admin';
      v_appt_id := NULL;
      v_dept_id := p_department_id;
    ELSE
      SELECT
        lp.position_type::text,
        la.id,
        lp.department_id,
        trim(sp.first_name || ' ' || sp.surname)
      INTO v_role_label, v_appt_id, v_dept_id, v_author_name
      FROM public.leadership_appointments la
      JOIN public.leadership_positions lp ON lp.id = la.position_id
      JOIN public.student_profiles sp ON sp.id = la.holder_user_id
      WHERE la.holder_user_id = v_actor
        AND la.status = 'active'
        AND sp.approval_status = 'approved'
      LIMIT 1;

      IF v_role_label IS NULL THEN
        RAISE EXCEPTION 'Only active HOCs or the website developer can publish official posts';
      END IF;

      IF v_role_label = 'general_hoc' THEN
        -- General HOC may publish college-wide (NULL) or targeted department announcements
        v_dept_id := p_department_id;
      ELSIF v_role_label = 'department_hoc' THEN
        -- Departmental HOC MUST stay strictly within their own department (no college-wide NULL)
        IF p_department_id IS NULL OR p_department_id <> v_dept_id THEN
          RAISE EXCEPTION 'Departmental HOCs can only publish official posts for their own department';
        END IF;
      ELSE
        RAISE EXCEPTION 'Unsupported leadership role';
      END IF;
    END IF;

    INSERT INTO public.community_posts (
      post_kind, title, body, department_id, public_author_id, public_author_name, official_role_label, official_appointment_id
    ) VALUES (
      'official', p_title, p_body, v_dept_id, v_actor, v_author_name, v_role_label, v_appt_id
    )
    RETURNING id INTO v_post_id;
  END IF;

  INSERT INTO public.community_post_identities (post_id, author_id)
  VALUES (v_post_id, v_actor);

  RETURN v_post_id;
END;
$$;

-- 11.6 Privacy-Safe Community Comment / Reply RPC
-- Public identity and role/badge are derived 100% on the server from auth.uid(),
-- the parent post, and verified database records (no client identity flags):
--   - Anonymous posts: comments and replies are ALWAYS anonymous.
--   - Official posts + pending student: ALWAYS anonymous (no verified badge).
--   - Official posts + approved student: real student identity + 'verified_student'.
--   - Official posts + active HOC: real identity + 'general_hoc' or 'department_hoc'
--     (Departmental HOCs remain restricted to their own department's official posts).
--   - Official posts + developer admin: developer identity + 'developer_admin'.
CREATE OR REPLACE FUNCTION public.create_community_comment(
  p_post_id uuid,
  p_body text,
  p_parent_comment_id uuid DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_post public.community_posts%ROWTYPE;
  v_parent_post_id uuid;
  v_student public.student_profiles%ROWTYPE;
  v_comment_id uuid;
  v_is_anonymous boolean;
  v_public_author_id uuid;
  v_public_author_name text;
  v_role_label text;
  v_appt_id uuid;
  v_holder_dept_id uuid;
BEGIN
  IF v_actor IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF NOT (public.is_active_community_student() OR public.is_developer_admin()) THEN
    RAISE EXCEPTION 'Only registered active students can comment';
  END IF;

  SELECT * INTO v_post
  FROM public.community_posts
  WHERE id = p_post_id
    AND is_deleted = false;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Target post not found';
  END IF;

  IF p_parent_comment_id IS NOT NULL THEN
    SELECT post_id INTO v_parent_post_id
    FROM public.community_comments
    WHERE id = p_parent_comment_id
      AND is_deleted = false;

    IF v_parent_post_id IS NULL OR v_parent_post_id <> p_post_id THEN
      RAISE EXCEPTION 'Parent comment does not belong to target post';
    END IF;
  END IF;

  IF v_post.post_kind = 'anonymous' THEN
    -- Rule 1: Comments and replies under anonymous posts are ALWAYS anonymous
    v_is_anonymous := true;
    v_public_author_id := NULL;
    v_public_author_name := NULL;
    v_role_label := NULL;
    v_appt_id := NULL;
  ELSE
    -- Parent post is 'official'
    IF public.is_developer_admin() THEN
      SELECT da.label INTO v_public_author_name
      FROM public.developer_admins da
      WHERE da.user_id = v_actor
        AND da.is_active = true
      LIMIT 1;

      v_is_anonymous := false;
      v_public_author_id := v_actor;
      v_role_label := 'developer_admin';
      v_appt_id := NULL;
    ELSE
      SELECT * INTO v_student
      FROM public.student_profiles sp
      WHERE sp.id = v_actor;

      IF NOT FOUND OR v_student.approval_status = 'rejected' THEN
        RAISE EXCEPTION 'Only registered active students can comment';
      END IF;

      IF v_student.approval_status = 'pending' THEN
        -- Pending students may participate anonymously and NEVER receive the verified badge
        v_is_anonymous := true;
        v_public_author_id := NULL;
        v_public_author_name := NULL;
        v_role_label := NULL;
        v_appt_id := NULL;
      ELSE
        -- Approved student: check active HOC leadership first, otherwise VERIFIED STUDENT
        v_public_author_name := trim(v_student.first_name || ' ' || v_student.surname);

        SELECT
          lp.position_type::text,
          la.id,
          lp.department_id
        INTO v_role_label, v_appt_id, v_holder_dept_id
        FROM public.leadership_appointments la
        JOIN public.leadership_positions lp ON lp.id = la.position_id
        WHERE la.holder_user_id = v_actor
          AND la.status = 'active'
        LIMIT 1;

        IF v_role_label = 'department_hoc' THEN
          IF v_post.department_id IS NULL OR v_post.department_id <> v_holder_dept_id THEN
            RAISE EXCEPTION 'Departmental HOCs can only comment on official posts within their own department';
          END IF;
        ELSIF v_role_label IS NULL THEN
          v_role_label := 'verified_student';
          v_appt_id := NULL;
        END IF;

        v_is_anonymous := false;
        v_public_author_id := v_actor;
      END IF;
    END IF;
  END IF;

  INSERT INTO public.community_comments (
    post_id,
    parent_comment_id,
    is_anonymous,
    public_author_id,
    public_author_name,
    official_role_label,
    official_appointment_id,
    body
  ) VALUES (
    p_post_id,
    p_parent_comment_id,
    v_is_anonymous,
    v_public_author_id,
    v_public_author_name,
    v_role_label,
    v_appt_id,
    p_body
  )
  RETURNING id INTO v_comment_id;

  INSERT INTO public.community_comment_identities (comment_id, author_id)
  VALUES (v_comment_id, v_actor);

  RETURN v_comment_id;
END;
$$;

-- Lock down execute permissions on ALL security helpers and privileged RPCs
REVOKE ALL ON FUNCTION public.is_developer_admin() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_developer_admin() TO authenticated;

REVOKE ALL ON FUNCTION public.is_active_community_student() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_active_community_student() TO authenticated;

REVOKE ALL ON FUNCTION public.is_approved_student() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_approved_student() TO authenticated;

REVOKE ALL ON FUNCTION public.current_student_department_id() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.current_student_department_id() TO authenticated;

REVOKE ALL ON FUNCTION public.current_student_cohort_id() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.current_student_cohort_id() TO authenticated;

REVOKE ALL ON FUNCTION public.current_student_academic_level() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.current_student_academic_level() TO authenticated;

REVOKE ALL ON FUNCTION public.is_active_general_hoc() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_active_general_hoc() TO authenticated;

REVOKE ALL ON FUNCTION public.is_active_department_hoc(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_active_department_hoc(uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.is_active_any_hoc() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_active_any_hoc() TO authenticated;

REVOKE ALL ON FUNCTION public.is_post_owner(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_post_owner(uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.is_comment_owner(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.is_comment_owner(uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.review_student_approval(uuid, public.student_approval_status, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.review_student_approval(uuid, public.student_approval_status, text) TO authenticated;

REVOKE ALL ON FUNCTION public.advance_current_cohort(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.advance_current_cohort(text) TO authenticated;

REVOKE ALL ON FUNCTION public.appoint_hoc(uuid, uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.appoint_hoc(uuid, uuid, text) TO authenticated;

REVOKE ALL ON FUNCTION public.end_hoc_appointment(uuid, public.leadership_appointment_status, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.end_hoc_appointment(uuid, public.leadership_appointment_status, text) TO authenticated;

REVOKE ALL ON FUNCTION public.create_community_post(public.community_post_kind, text, text, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_community_post(public.community_post_kind, text, text, uuid) TO authenticated;

REVOKE ALL ON FUNCTION public.create_community_comment(uuid, text, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.create_community_comment(uuid, text, uuid) TO authenticated;

-- ----------------------------------------------------------------------------
-- 12. ROW-LEVEL SECURITY (RLS) POLICIES
-- ----------------------------------------------------------------------------

-- 12.1 developer_admins: No direct client access; managed by service_role/SQL only
-- (RLS enabled with zero policies intentionally blocks all PostgREST reads/writes)

-- 12.2 cohorts & cohort_advancement_history
CREATE POLICY cohorts_select_authenticated
  ON public.cohorts FOR SELECT TO authenticated
  USING (true);

CREATE POLICY cohorts_write_developer_admin
  ON public.cohorts FOR ALL TO authenticated
  USING (public.is_developer_admin())
  WITH CHECK (public.is_developer_admin());

CREATE POLICY cohort_advancement_history_select_admin
  ON public.cohort_advancement_history FOR SELECT TO authenticated
  USING (public.is_developer_admin() OR public.is_active_any_hoc());

-- 12.3 departments
CREATE POLICY departments_select_active_anon
  ON public.departments FOR SELECT TO anon
  USING (is_active = true);

CREATE POLICY departments_select_authenticated
  ON public.departments FOR SELECT TO authenticated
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
    AND approval_status = 'pending'
    AND EXISTS (
      SELECT 1
      FROM public.cohorts c
      WHERE c.id = cohort_id
        AND c.is_current = true
        AND c.current_level = academic_level
    )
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
-- Pending and approved students can read community posts; anonymous author IDs do not exist here.
CREATE POLICY community_posts_select_community_students_or_admin
  ON public.community_posts FOR SELECT TO authenticated
  USING (
    is_deleted = false
    AND (public.is_active_community_student() OR public.is_developer_admin())
  );

-- Inserts go strictly through create_community_post() RPC.
CREATE POLICY community_posts_update_owner_or_admin
  ON public.community_posts FOR UPDATE TO authenticated
  USING (
    (public.is_post_owner(id) AND public.is_active_community_student())
    OR public.is_developer_admin()
  )
  WITH CHECK (
    (public.is_post_owner(id) AND public.is_active_community_student())
    OR public.is_developer_admin()
  );

CREATE POLICY community_posts_delete_owner_or_admin
  ON public.community_posts FOR DELETE TO authenticated
  USING (
    (public.is_post_owner(id) AND public.is_active_community_student())
    OR public.is_developer_admin()
  );

-- Private identities: ONLY Developer Admin can inspect anonymous authorship
CREATE POLICY community_post_identities_select_developer_only
  ON public.community_post_identities FOR SELECT TO authenticated
  USING (public.is_developer_admin());

-- 12.8 community_post_media (pending & approved students)
CREATE POLICY community_post_media_select_community
  ON public.community_post_media FOR SELECT TO authenticated
  USING (
    (public.is_active_community_student() OR public.is_developer_admin())
    AND EXISTS (
      SELECT 1 FROM public.community_posts cp
      WHERE cp.id = community_post_media.post_id
        AND cp.is_deleted = false
    )
  );

CREATE POLICY community_post_media_insert_post_owner
  ON public.community_post_media FOR INSERT TO authenticated
  WITH CHECK (
    (
      (public.is_post_owner(post_id) AND public.is_active_community_student())
      OR public.is_developer_admin()
    )
    AND EXISTS (
      SELECT 1 FROM public.community_posts cp
      WHERE cp.id = community_post_media.post_id
        AND cp.is_deleted = false
    )
  );

CREATE POLICY community_post_media_delete_post_owner
  ON public.community_post_media FOR DELETE TO authenticated
  USING (
    (public.is_post_owner(post_id) AND public.is_active_community_student())
    OR public.is_developer_admin()
  );

-- 12.9 community_post_likes (pending & approved students; individual user_ids kept private)
CREATE POLICY community_post_likes_select_own_or_admin
  ON public.community_post_likes FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_developer_admin());

CREATE POLICY community_post_likes_insert_community
  ON public.community_post_likes FOR INSERT TO authenticated
  WITH CHECK (
    user_id = auth.uid()
    AND (public.is_active_community_student() OR public.is_developer_admin())
  );

CREATE POLICY community_post_likes_delete_own
  ON public.community_post_likes FOR DELETE TO authenticated
  USING (
    user_id = auth.uid()
    AND (public.is_active_community_student() OR public.is_developer_admin())
  );

-- 12.10 community_comments & private identities (pending & approved students)
CREATE POLICY community_comments_select_community
  ON public.community_comments FOR SELECT TO authenticated
  USING (
    is_deleted = false
    AND (public.is_active_community_student() OR public.is_developer_admin())
  );

CREATE POLICY community_comments_update_owner_or_admin
  ON public.community_comments FOR UPDATE TO authenticated
  USING (
    (public.is_comment_owner(id) AND public.is_active_community_student())
    OR public.is_developer_admin()
  )
  WITH CHECK (
    (public.is_comment_owner(id) AND public.is_active_community_student())
    OR public.is_developer_admin()
  );

CREATE POLICY community_comments_delete_owner_or_admin
  ON public.community_comments FOR DELETE TO authenticated
  USING (
    (public.is_comment_owner(id) AND public.is_active_community_student())
    OR public.is_developer_admin()
  );

CREATE POLICY community_comment_identities_select_developer_only
  ON public.community_comment_identities FOR SELECT TO authenticated
  USING (public.is_developer_admin());

-- 12.11 timetables & timetable_versions
--   - Pending students have ZERO access.
--   - cohort_approved requires is_approved_student(), cohort_id, and academic_level match.
--   - department_approved requires is_approved_student(), cohort_id, academic_level, and department_id match.
--   - General HOC CANNOT create, edit, or delete departmental timetables.
--   - Departmental HOC can manage ONLY department_approved timetables in their own department.
CREATE POLICY timetables_select_scoped
  ON public.timetables FOR SELECT TO authenticated
  USING (
    public.is_developer_admin()
    OR (department_id IS NOT NULL AND public.is_active_department_hoc(department_id))
    OR (
      is_active = true
      AND public.is_approved_student()
      AND cohort_id = public.current_student_cohort_id()
      AND academic_level = public.current_student_academic_level()
      AND (
        access_scope = 'cohort_approved'
        OR (
          access_scope = 'department_approved'
          AND department_id = public.current_student_department_id()
        )
      )
    )
  );

CREATE POLICY timetables_write_authorized
  ON public.timetables FOR ALL TO authenticated
  USING (
    public.is_developer_admin()
    OR (
      department_id IS NOT NULL
      AND access_scope = 'department_approved'
      AND public.is_active_department_hoc(department_id)
    )
  )
  WITH CHECK (
    public.is_developer_admin()
    OR (
      department_id IS NOT NULL
      AND access_scope = 'department_approved'
      AND public.is_active_department_hoc(department_id)
    )
  );

CREATE POLICY timetable_versions_select_scoped
  ON public.timetable_versions FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.timetables t
      WHERE t.id = timetable_versions.timetable_id
        AND (
          public.is_developer_admin()
          OR (t.department_id IS NOT NULL AND public.is_active_department_hoc(t.department_id))
          OR (
            t.is_active = true
            AND public.is_approved_student()
            AND t.cohort_id = public.current_student_cohort_id()
            AND t.academic_level = public.current_student_academic_level()
            AND (
              t.access_scope = 'cohort_approved'
              OR (
                t.access_scope = 'department_approved'
                AND t.department_id = public.current_student_department_id()
              )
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
          OR (
            t.department_id IS NOT NULL
            AND t.access_scope = 'department_approved'
            AND public.is_active_department_hoc(t.department_id)
          )
        )
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.timetables t
      WHERE t.id = timetable_versions.timetable_id
        AND (
          public.is_developer_admin()
          OR (
            t.department_id IS NOT NULL
            AND t.access_scope = 'department_approved'
            AND public.is_active_department_hoc(t.department_id)
          )
        )
    )
  );

-- 12.12 academic_resources
--   - Pending students have ZERO access.
--   - cohort_approved requires is_approved_student(), cohort_id, and academic_level match.
--   - department_approved requires is_approved_student(), cohort_id, academic_level, and department_id match.
--   - General HOC CANNOT create, edit, or delete departmental resources.
--   - Departmental HOC manages ONLY department_approved resources in their own department.
CREATE POLICY academic_resources_select_scoped
  ON public.academic_resources FOR SELECT TO authenticated
  USING (
    public.is_developer_admin()
    OR (department_id IS NOT NULL AND public.is_active_department_hoc(department_id))
    OR (
      is_published = true
      AND public.is_approved_student()
      AND cohort_id = public.current_student_cohort_id()
      AND academic_level = public.current_student_academic_level()
      AND (
        access_scope = 'cohort_approved'
        OR (
          access_scope = 'department_approved'
          AND department_id = public.current_student_department_id()
        )
      )
    )
  );

CREATE POLICY academic_resources_write_authorized
  ON public.academic_resources FOR ALL TO authenticated
  USING (
    public.is_developer_admin()
    OR (
      department_id IS NOT NULL
      AND access_scope = 'department_approved'
      AND public.is_active_department_hoc(department_id)
    )
  )
  WITH CHECK (
    public.is_developer_admin()
    OR (
      department_id IS NOT NULL
      AND access_scope = 'department_approved'
      AND public.is_active_department_hoc(department_id)
    )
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
