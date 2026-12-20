-- V41 Supabase migration for Karuarasa
-- Run in Supabase SQL Editor. Safe to re-run.

-- 1) Extend progress report fields used by V40.
ALTER TABLE public.karuarasa_progress
  ADD COLUMN IF NOT EXISTS scope text,
  ADD COLUMN IF NOT EXISTS job text,
  ADD COLUMN IF NOT EXISTS previous_progress numeric NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS daily_progress numeric NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS weather text,
  ADD COLUMN IF NOT EXISTS note text,
  ADD COLUMN IF NOT EXISTS created_at timestamptz NOT NULL DEFAULT now();

-- 2) Extend photo metadata.
ALTER TABLE public.karuarasa_photos
  ADD COLUMN IF NOT EXISTS scope text,
  ADD COLUMN IF NOT EXISTS job text,
  ADD COLUMN IF NOT EXISTS stage text,
  ADD COLUMN IF NOT EXISTS original_name text,
  ADD COLUMN IF NOT EXISTS description text;

-- 3) Public Owner reads only safe progress/report/photo metadata.
REVOKE SELECT ON public.karuarasa_progress FROM anon;
GRANT SELECT (work_item_id, report_date, target_percent, actual_percent, scope, job,
              previous_progress, daily_progress, weather, note, created_at)
ON public.karuarasa_progress TO anon;

REVOKE SELECT ON public.karuarasa_reports FROM anon;
GRANT SELECT (report_date, title) ON public.karuarasa_reports TO anon;

REVOKE SELECT ON public.karuarasa_photos FROM anon;
GRANT SELECT (file_path, caption, report_date, scope, job, stage, original_name, description, created_at)
ON public.karuarasa_photos TO anon;

-- 4) Keep financial amount unavailable to anonymous Owner.
REVOKE SELECT ON public.karuarasa_work_items FROM anon;
GRANT SELECT (rab_no, scope, item_name, volume, unit, weight, start_date, end_date)
ON public.karuarasa_work_items TO anon;

-- 5) Make the agreed Owner-visible photo bucket public.
-- Only use this bucket for non-sensitive construction documentation.
UPDATE storage.buckets
SET public = true, file_size_limit = 5242880,
    allowed_mime_types = ARRAY['image/jpeg','image/png','image/webp']
WHERE id = 'karuarasa-photos';

-- Public read of files in this one bucket.
DROP POLICY IF EXISTS "owner_public_read_karuarasa_photos" ON storage.objects;
CREATE POLICY "owner_public_read_karuarasa_photos"
ON storage.objects FOR SELECT TO anon, authenticated
USING (bucket_id = 'karuarasa-photos');

-- Admin-only upload/delete. Requires app_metadata.role = admin.
DROP POLICY IF EXISTS "admin_insert_karuarasa_photos" ON storage.objects;
CREATE POLICY "admin_insert_karuarasa_photos"
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (
  bucket_id = 'karuarasa-photos'
  AND (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
);

DROP POLICY IF EXISTS "admin_update_karuarasa_photos" ON storage.objects;
CREATE POLICY "admin_update_karuarasa_photos"
ON storage.objects FOR UPDATE TO authenticated
USING (
  bucket_id = 'karuarasa-photos'
  AND (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
)
WITH CHECK (
  bucket_id = 'karuarasa-photos'
  AND (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
);

DROP POLICY IF EXISTS "admin_delete_karuarasa_photos" ON storage.objects;
CREATE POLICY "admin_delete_karuarasa_photos"
ON storage.objects FOR DELETE TO authenticated
USING (
  bucket_id = 'karuarasa-photos'
  AND (auth.jwt() -> 'app_metadata' ->> 'role') = 'admin'
);

-- 6) Admin can manage report metadata; public Owner only reads the explicit safe columns above.


-- 7) V41 cash ledger fields (idempotent).
ALTER TABLE public.karuarasa_expenses
  ADD COLUMN IF NOT EXISTS type text NOT NULL DEFAULT 'out',
  ADD COLUMN IF NOT EXISTS category text NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS note text NOT NULL DEFAULT '';

-- 8) Authenticated Admin privileges. The JWT app_metadata.role must equal 'admin'.
GRANT SELECT ON public.karuarasa_work_items TO authenticated;
GRANT UPDATE (start_date, end_date) ON public.karuarasa_work_items TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.karuarasa_progress TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.karuarasa_photos TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.karuarasa_expenses TO authenticated;

ALTER TABLE public.karuarasa_work_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.karuarasa_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.karuarasa_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.karuarasa_expenses ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS v41_admin_work_items_update ON public.karuarasa_work_items;
CREATE POLICY v41_admin_work_items_update ON public.karuarasa_work_items
FOR UPDATE TO authenticated
USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
WITH CHECK ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_progress_insert ON public.karuarasa_progress;
CREATE POLICY v41_admin_progress_insert ON public.karuarasa_progress
FOR INSERT TO authenticated
WITH CHECK ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_progress_delete ON public.karuarasa_progress;
CREATE POLICY v41_admin_progress_delete ON public.karuarasa_progress
FOR DELETE TO authenticated
USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_photos_insert ON public.karuarasa_photos;
CREATE POLICY v41_admin_photos_insert ON public.karuarasa_photos
FOR INSERT TO authenticated
WITH CHECK ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_photos_delete ON public.karuarasa_photos;
CREATE POLICY v41_admin_photos_delete ON public.karuarasa_photos
FOR DELETE TO authenticated
USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_expenses_select ON public.karuarasa_expenses;
CREATE POLICY v41_admin_expenses_select ON public.karuarasa_expenses
FOR SELECT TO authenticated
USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_expenses_insert ON public.karuarasa_expenses;
CREATE POLICY v41_admin_expenses_insert ON public.karuarasa_expenses
FOR INSERT TO authenticated
WITH CHECK ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_expenses_update ON public.karuarasa_expenses;
CREATE POLICY v41_admin_expenses_update ON public.karuarasa_expenses
FOR UPDATE TO authenticated
USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
WITH CHECK ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

DROP POLICY IF EXISTS v41_admin_expenses_delete ON public.karuarasa_expenses;
CREATE POLICY v41_admin_expenses_delete ON public.karuarasa_expenses
FOR DELETE TO authenticated
USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');

-- Keep the expense table inaccessible to anonymous Owner.
REVOKE ALL ON public.karuarasa_expenses FROM anon;


-- 9) Explicit RLS read policies (safe public columns are still enforced by GRANT).
DROP POLICY IF EXISTS v41_owner_read_work_items ON public.karuarasa_work_items;
CREATE POLICY v41_owner_read_work_items ON public.karuarasa_work_items
FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS v41_owner_read_progress ON public.karuarasa_progress;
CREATE POLICY v41_owner_read_progress ON public.karuarasa_progress
FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS v41_owner_read_photos ON public.karuarasa_photos;
CREATE POLICY v41_owner_read_photos ON public.karuarasa_photos
FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS v41_admin_read_expenses ON public.karuarasa_expenses;
CREATE POLICY v41_admin_read_expenses ON public.karuarasa_expenses
FOR SELECT TO authenticated
USING ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');


-- Refresh PostgREST schema cache so the new expense columns are recognized immediately.
NOTIFY pgrst, 'reload schema';
