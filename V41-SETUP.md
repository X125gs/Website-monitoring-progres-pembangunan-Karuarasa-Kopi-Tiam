# V41 deployment checklist

V41 is isolated on branch `v41-supabase-migration`. Do not merge it into `main` until the checks below pass.

## 1. Apply the database migration
1. Open Supabase project **GARIS DENAH DASHBOARD MONITORING**.
2. Open SQL Editor.
3. Open `supabase/v41-migration.sql` from this branch, copy the complete contents, and run it.
4. Confirm the query finishes successfully.

## 2. Create the Admin account
1. In Supabase, open Authentication → Users → Add user.
2. Create the Admin email/password.
3. Copy `supabase/admin-role-template.sql` into SQL Editor.
4. Replace `GANTI_DENGAN_EMAIL_ADMIN` with the exact email, then run it.
5. Sign in again in the dashboard so the new JWT contains `app_metadata.role = admin`.

Do not set the role in user-editable user_metadata. The dashboard checks app_metadata.

## 3. Publish the V41 branch for testing
In GitHub repository Settings → Pages:
1. Under Build and deployment, choose Deploy from a branch.
2. Select branch `v41-supabase-migration` and folder `/(root)`.
3. Save and wait for the Pages deployment to finish.

Test URL:
`https://x125gs.github.io/Website-monitoring-progres-pembangunan-Karuarasa-Kopi-Tiam/`

## 4. Required acceptance tests
- Owner view loads 37 work items, progress, schedule, and public photos.
- Owner cannot retrieve `karuarasa_work_items.amount` or any `karuarasa_expenses` rows.
- Admin sign-in works only for the account whose app_metadata role is admin.
- Admin can see RAB amounts and cash ledger.
- Admin can save a progress report and refresh to confirm it persists.
- Admin can upload a photo; Owner can view it.
- Admin can delete a photo and a cash transaction.
- Refresh and a second browser/device show the same progress and photos.
- No Netlify Functions requests appear in browser Network.
- Exported Owner report contains no contract amount or cash/expense information.

Do not delete Netlify Blobs or the old deployment until all tests pass.
