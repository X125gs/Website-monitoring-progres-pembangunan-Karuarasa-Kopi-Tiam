-- V41: run this only AFTER creating the Admin user in Supabase Authentication.
-- Replace the email with the exact Admin account email.
-- This writes app_metadata (not user-editable user_metadata), which the app checks in the JWT.
UPDATE auth.users
SET raw_app_meta_data = COALESCE(raw_app_meta_data, '{}'::jsonb)
  || jsonb_build_object('role', 'admin')
WHERE email = 'GANTI_DENGAN_EMAIL_ADMIN';

-- Verify exactly one row was updated. Then sign out and sign back in to refresh the JWT.
