# DoorProof AI — Complete Supabase, UK Demo Seed & Vercel Setup Guide

## 1. SQL Execution Order (Supabase Dashboard → SQL Editor)
1. **Schema, RLS & Private Storage (Required Once):**
   - Open `DOORPROOF_SETUP.sql` → Copy all → Paste into **Supabase Dashboard → SQL Editor → New Query** → Click **Run**.
2. **UK Fire-Door Demo Data (Optional, Safe & Repeatable):**
   - Open `DOORPROOF_UK_DEMO_SEED.sql` → Copy all → Paste into **Supabase SQL Editor → New Query** → Click **Run**.
   - Creates a dedicated **Apex UK Fire Door Compliance Ltd (Demo)** organization containing:
     - 2 UK Clients (`Oakwood Housing Trust`, `Thames Commercial Estates`)
     - 3 UK Buildings with floors/areas (`Maple Court Residential Tower`, `Willowbrook Sheltered Housing`, `Bishopsgate Exchange House`)
     - 18 UK Fire Doors (`FD30`, `FD30s`, `FD60`, `FD60s`) with QR tokens
     - UK Fire Door Checklist Template (`FD30/FD30s/FD60 — BS 8214 Aligned`)
     - 3 Inspections (2 Completed, 1 In Progress) with mm gap measurements
     - 5 Deficiencies across all lifecycle statuses (`Open`, `Assigned`, `In Progress`, `Ready for Verification`, `Verified`)
     - 4 Remediation Tasks, 2 Sample Reports, Notifications & Audit Logs
   - Automatically links your registered Supabase user as `owner` of the Demo Org without touching real tenant data.

## 2. Demo Login Credentials
- **On your own Supabase project:** Sign in with your registered user (linked automatically by `DOORPROOF_UK_DEMO_SEED.sql`), or create a dedicated prospect account in **Supabase → Authentication → Users → Add user** (check **Auto Confirm User**), then set `v_target_email` in `DOORPROOF_UK_DEMO_SEED.sql` and re-run.
- **On the Design Arena hosted preview:**
  - Owner: `owner@apexfiredoor.com` / `DoorProof2026!`
  - Inspector: `inspector@apexfiredoor.com` / `DoorProof2026!`
  - Technician: `tech@apexfiredoor.com` / `DoorProof2026!`
  - Client Portal: `facilities@mercyhealth.org` / `DoorProof2026!`

## 3. Exact Vercel Environment Variables (Fixes "Invalid or expired session token")
Ensure **ALL FIVE** of these point to the **EXACT SAME** Supabase project in **Vercel → Settings → Environment Variables**, then Redeploy:
- `VITE_SUPABASE_URL` = `https://<your-ref>.supabase.co`
- `VITE_SUPABASE_ANON_KEY` = `<your-anon-key>`
- `NEXT_PUBLIC_SUPABASE_URL` = `https://<your-ref>.supabase.co`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY` = `<your-anon-key>`
- `SUPABASE_SERVICE_ROLE_KEY` = `<your-service-role-key>` *(Server-only — never prefix with `VITE_`)*

## 4. Optional AI Assistant & Email Alert Secrets
### AI Assistant Edge Function (`supabase/functions/ai-assist`)
Supports **OpenAI**, **Anthropic**, or **Google Gemini**. Run ONE of the secret commands below, then deploy:
```bash
supabase login
supabase link --project-ref <YOUR_PROJECT_REF>

# Choose ONE provider secret:
supabase secrets set OPENAI_API_KEY=sk-...
# OR: supabase secrets set ANTHROPIC_API_KEY=sk-ant-...
# OR: supabase secrets set GEMINI_API_KEY=AIza...

supabase functions deploy ai-assist
```
*(Also mirror the same key in Vercel Project Settings so `/api/workspace` reports `aiConfigured: true`.)*

### Transactional Email Alerts (Resend)
Set in **Vercel → Settings → Environment Variables** (and Redeploy):
- `RESEND_API_KEY` = `re_...`
- `RESEND_FROM_EMAIL` = `DoorProof AI <notifications@yourdomain.co.uk>`

## 5. End-to-End Verification Checklist
1. **Session & Auth:** Sign in → Reload Dashboard & Clients → Zero `"Invalid or expired session token"` errors; tokens auto-refresh seamlessly and expired sessions cleanly redirect to `/login?expired=1`.
2. **Portfolio & CSV:** Clients → Buildings → Fire Doors → Click **Bulk CSV Import** → Download UK Sample CSV → Upload → Inspect validation preview → Import doors with QR tags.
3. **Inspection + Gap Measurements + Offline Queue:** Inspections → Open `INS-UK-2026-024` (or create new with UK BS 8214 template) → Record Top/Hinge/Latch/Threshold gaps (mm) → Toggle offline in DevTools to verify draft queues locally & auto-syncs when online → Upload photo → Log deficiency → Submit.
4. **Deficiency → Remediation → Verification → Report:** Deficiencies → Assign technician → Remediation → Upload before/after photos → Submit for Verification → Approve as Inspector/Owner → Reports → Compile Live PDF Preview → Publish to Client Portal or generate Expiring Signed Share Link.
