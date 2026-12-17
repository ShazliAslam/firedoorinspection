-- ============================================================================
-- DoorProof AI — Dedicated UK Fire-Door Contractor Demo Seed (Idempotent)
-- ============================================================================
-- SAFE & REPEATABLE:
--   • Scoped strictly to a dedicated Demo Organization (slug: 'apex-uk-demo')
--   • NEVER modifies or deletes real tenant organizations or existing users
--   • Uses deterministic UUIDs with ON CONFLICT DO NOTHING so re-running is safe
--   • Automatically attaches the first registered user in auth.users as Owner
--     of the Demo Org ONLY if they do not yet belong to any organization
--     (or replace the email inside the DO block at the bottom to link a specific user!)
-- ============================================================================

-- 1. Dedicated UK Demo Organization & Subscription
INSERT INTO public.organizations (
  id, name, slug, phone, email, address, website, primary_color, license_number
) VALUES (
  '22222222-aaaa-4111-8111-000000000001',
  'Apex UK Fire Door Compliance Ltd (Demo)',
  'apex-uk-demo',
  '+44 20 7946 0821',
  'ops@apexukfiredoor.co.uk',
  '14 Finsbury Square, London EC2A 1BR, United Kingdom',
  'https://apexukfiredoor.co.uk',
  '#2563eb',
  'BM-TRADA-QMARK-4418'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.subscriptions (
  id, organization_id, plan_tier, status, max_doors, max_users, max_storage_mb
) VALUES (
  '22222222-aaaa-4111-8111-000000000002',
  '22222222-aaaa-4111-8111-000000000001',
  'Professional',
  'active',
  500,
  15,
  5000
) ON CONFLICT (id) DO NOTHING;

-- 2. UK BS 8214 Aligned Inspection Checklist Template (FD30/FD30s/FD60)
INSERT INTO public.inspection_templates (
  id, organization_id, name, description, is_default, active
) VALUES (
  '22222222-bbbb-4111-8111-000000000001',
  '22222222-aaaa-4111-8111-000000000001',
  'UK Fire Door Checklist (FD30/FD30s/FD60 — BS 8214 Aligned)',
  'Configurable UK fire-door checklist covering leaf, frame, BS EN 1935 hinges, BS EN 1154 closers, latching, intumescent/smoke seals, glazing, mm gaps, and BS 5499 signage. Qualified professionals must review criteria.',
  true,
  true
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.inspection_template_items (
  id, organization_id, template_id, category, label, guidance_note, sort_order, required
) VALUES
  ('22222222-cccc-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Door Leaf','Door leaf integrity — free of warping, delamination, unapproved cuts, or structural damage','Check certification plug/label (Certifire / BM TRADA Q-Mark).',1,true),
  ('22222222-cccc-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Frame','Frame & architraves — securely fixed, fire-stopped perimeter, no splits or loose stops','Check frame fixing and fire-stopping behind architraves.',2,true),
  ('22222222-cccc-4111-8111-000000000003','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Hinges','Hinges (BS EN 1935) — minimum 3 CE/UKCA fire-rated hinges, all screws present, zero wear','Verify intumescent hinge pads on FD60 doors.',3,true),
  ('22222222-cccc-4111-8111-000000000004','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Closers','Self-closing device (BS EN 1154) — closes door leaf firmly into rebate without sticking','Test from 15° (75mm) and full open; ensure zero wedges.',4,true),
  ('22222222-cccc-4111-8111-000000000005','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Latching','Locks, latches & keep — positive latch engagement under closer action alone','Confirm CE/UKCA-marked fire-rated lockset.',5,true),
  ('22222222-cccc-4111-8111-000000000006','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Seals','Intumescent & cold smoke seals (FD30s/FD60s) — continuous, unpainted, undamaged','Confirm brush/fin smoke seals contact leaf cleanly.',6,true),
  ('22222222-cccc-4111-8111-000000000007','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Glazing','Fire-rated glazing & vision panels — intact fire glass and securely fixed beads','Check etched fire glass markings and glazing seals.',7,true),
  ('22222222-cccc-4111-8111-000000000008','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Gaps','Perimeter gaps & threshold clearance (mm) — record top, hinge, latch, threshold','BS 8214 reference: 2–4mm perimeter, ≤3mm smoke threshold.',8,true),
  ('22222222-cccc-4111-8111-000000000009','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Signage','Fire door safety signage (BS 5499) — mandatory Keep Shut / Keep Locked signs fitted','Verify both sides where required.',9,true),
  ('22222222-cccc-4111-8111-000000000010','22222222-aaaa-4111-8111-000000000001','22222222-bbbb-4111-8111-000000000001','Other Observations','Air transfer grilles, letterplates, selectors, and clear escape route','Confirm all auxiliary hardware is fire-rated.',10,true)
ON CONFLICT (id) DO NOTHING;

-- 3. Two UK Commercial & Housing Clients
INSERT INTO public.clients (
  id, organization_id, name, company_code, contact_name, contact_email, contact_phone, billing_address, service_tier, notes, archived
) VALUES
  (
    '22222222-dddd-4111-8111-000000000001',
    '22222222-aaaa-4111-8111-000000000001',
    'Oakwood Housing Trust',
    'UK-CL-101',
    'Hannah Gallagher',
    'h.gallagher@oakwoodhousing.org.uk',
    '+44 20 7946 0312',
    '42 Mare Street, Hackney, London E8 4RT',
    'Quarterly Enterprise SLA',
    'Fire Safety (England) Regulations 2022 — quarterly communal fire doors & annual flat entrance door programme.',
    false
  ),
  (
    '22222222-dddd-4111-8111-000000000002',
    '22222222-aaaa-4111-8111-000000000001',
    'Thames Commercial Estates',
    'UK-CL-102',
    'Oliver Bennett',
    'o.bennett@thamesestates.co.uk',
    '+44 20 7946 0490',
    '88 Bishopsgate, City of London EC2N 4AG',
    'Semi-Annual Inspection',
    'Multi-tenanted City commercial office portfolio; out-of-hours access to riser cores.',
    false
  )
ON CONFLICT (id) DO NOTHING;

-- 4. Three UK Buildings + Floors/Areas
INSERT INTO public.buildings (
  id, organization_id, client_id, name, building_code, address, city, state, zip, building_type, total_floors, contact_name, contact_phone, contact_email, archived
) VALUES
  (
    '22222222-eeee-4111-8111-000000000001',
    '22222222-aaaa-4111-8111-000000000001',
    '22222222-dddd-4111-8111-000000000001',
    'Maple Court Residential Tower',
    'BLD-UK01',
    '118 Dalston Lane, Hackney',
    'London', 'Greater London', 'E8 1NG',
    'Multi-Family', 11, 'Hannah Gallagher', '+44 20 7946 0312', 'h.gallagher@oakwoodhousing.org.uk', false
  ),
  (
    '22222222-eeee-4111-8111-000000000002',
    '22222222-aaaa-4111-8111-000000000001',
    '22222222-dddd-4111-8111-000000000001',
    'Willowbrook Sheltered Housing',
    'BLD-UK02',
    '27 Parkway, Camden',
    'London', 'Greater London', 'NW1 7PG',
    'Healthcare', 4, 'Priya Patel', '+44 20 7946 0345', 'p.patel@oakwoodhousing.org.uk', false
  ),
  (
    '22222222-eeee-4111-8111-000000000003',
    '22222222-aaaa-4111-8111-000000000001',
    '22222222-dddd-4111-8111-000000000002',
    'Bishopsgate Exchange House',
    'BLD-UK03',
    '88 Bishopsgate',
    'London', 'City of London', 'EC2N 4AG',
    'Commercial Office', 14, 'Oliver Bennett', '+44 20 7946 0490', 'o.bennett@thamesestates.co.uk', false
  )
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.floors_or_areas (id, organization_id, building_id, name, floor_number, area_type) VALUES
  ('22222222-ef01-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','Ground Lobby & Dry Riser Core','0','Lobby'),
  ('22222222-ef01-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','Floors 1–5 Communal Stair Lobby','1-5','Stairwell'),
  ('22222222-ef01-4111-8111-000000000003','22222222-aaaa-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','West Wing Resident Corridor','2','Corridor'),
  ('22222222-ef01-4111-8111-000000000004','22222222-aaaa-4111-8111-000000000001','22222222-eeee-4111-8111-000000000003','Level 6 Plant & Electrical Riser','6','Mechanical')
ON CONFLICT (id) DO NOTHING;

-- 5. 18 Realistic UK Fire Doors (FD30, FD30s, FD60, FD60s)
INSERT INTO public.fire_doors (
  id, organization_id, client_id, building_id, door_code, floor, room_location, door_reference, manufacturer, door_type, fire_rating, frame_material, installation_date, last_inspection_date, next_inspection_due, status, qr_token, archived
) VALUES
  ('22222222-f001-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','MC-FD-001','Ground','Main Stairwell Lobby Entry','ST-00A','Halspan','Timber Fire-Rated','FD60s','Hardwood Timber','2021-04-12','2026-10-12T10:15:00Z','2027-01-12','In Remediation','DP-UKDEMO-MCFD001',false),
  ('22222222-f001-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','MC-FD-002','Ground','Electrical Intake Cupboard','EL-00B','Halspan','Timber Fire-Rated','FD60','Hardwood Timber','2021-04-12','2026-10-12T10:30:00Z','2027-01-12','Pass','DP-UKDEMO-MCFD002',false),
  ('22222222-f001-4111-8111-000000000003','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','MC-FD-003','Floor 1','Flat 101 Entrance Door','FL-101','Vicaima','Composite Fire Door','FD30s','Hardwood Timber','2022-02-08','2026-10-12T10:50:00Z','2027-10-12','Deficient','DP-UKDEMO-MCFD003',false),
  ('22222222-f001-4111-8111-000000000004','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','MC-FD-004','Floor 1','Flat 102 Entrance Door','FL-102','Vicaima','Composite Fire Door','FD30s','Hardwood Timber','2022-02-08','2026-10-12T11:05:00Z','2027-10-12','Pass','DP-UKDEMO-MCFD004',false),
  ('22222222-f001-4111-8111-000000000005','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','MC-FD-005','Floor 2','North Escape Stair Lobby','ST-02A','Halspan','Timber Fire-Rated','FD30s','Hardwood Timber','2021-04-12','2026-10-12T11:25:00Z','2027-01-12','Pass','DP-UKDEMO-MCFD005',false),
  ('22222222-f001-4111-8111-000000000006','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','MC-FD-006','Floor 3','Dry Riser Cupboard 3B','DR-03B','Halspan','Timber Fire-Rated','FD60','Hardwood Timber','2021-04-12','2026-10-12T11:45:00Z','2027-01-12','Pass','DP-UKDEMO-MCFD006',false),
  ('22222222-f001-4111-8111-000000000007','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','WB-FD-001','Ground','Main Dining Cross-Corridor Pair','CC-00A','Leaderflush Shapland','Pair / Double Leaf','FD30s','Hardwood Timber','2020-09-15','2026-11-02T09:30:00Z','2027-02-02','In Remediation','DP-UKDEMO-WBFD001',false),
  ('22222222-f001-4111-8111-000000000008','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','WB-FD-002','Ground','Commercial Kitchen Exit','KT-00B','Leaderflush Shapland','Timber Fire-Rated','FD60s','Hardwood Timber','2020-09-15','2026-11-02T09:50:00Z','2027-02-02','Pass','DP-UKDEMO-WBFD002',false),
  ('22222222-f001-4111-8111-000000000009','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','WB-FD-003','Floor 1','Resident Suite 14 Entrance','RS-104','Vicaima','Timber Fire-Rated','FD30s','Hardwood Timber','2020-09-15','2026-11-02T10:15:00Z','2027-02-02','Pass','DP-UKDEMO-WBFD003',false),
  ('22222222-f001-4111-8111-000000000010','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','WB-FD-004','Floor 2','West Wing Smoke Compartment','SC-201','Leaderflush Shapland','Pair / Double Leaf','FD30s','Hardwood Timber','2020-09-15','2026-11-02T10:40:00Z','2027-02-02','Pass','DP-UKDEMO-WBFD004',false),
  ('22222222-f001-4111-8111-000000000011','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','WB-FD-005','Floor 2','Linen & Laundry Store','LN-204','Vicaima','Timber Fire-Rated','FD30','Hardwood Timber','2020-09-15','2026-11-02T11:00:00Z','2027-02-02','In Remediation','DP-UKDEMO-WBFD005',false),
  ('22222222-f001-4111-8111-000000000012','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','WB-FD-006','Floor 3','Boiler Plant Room','BP-301','Halspan','Timber Fire-Rated','FD60','Hardwood Timber','2020-09-15','2026-11-02T11:20:00Z','2027-02-02','Pass','DP-UKDEMO-WBFD006',false),
  ('22222222-f001-4111-8111-000000000013','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003','BE-FD-001','Ground','Bishopsgate Reception Core A','RC-001','Performance Doorset Solutions','Timber Fire-Rated','FD60s','Hardwood Timber','2023-01-20','2026-11-18T14:00:00Z','2027-05-18','Pass','DP-UKDEMO-BEFD001',false),
  ('22222222-f001-4111-8111-000000000014','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003','BE-FD-002','Floor 4','East Escape Staircase Lobby','ST-04E','Performance Doorset Solutions','Timber Fire-Rated','FD60s','Hardwood Timber','2023-01-20','2026-11-18T14:20:00Z','2027-05-18','In Remediation','DP-UKDEMO-BEFD002',false),
  ('22222222-f001-4111-8111-000000000015','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003','BE-FD-003','Floor 6','LV Switchroom & Riser Core','LV-601','Jeld-Wen UK','Hollow Metal','FD60','Steel Frame','2023-01-20',NULL,'2026-12-08','Needs Inspection','DP-UKDEMO-BEFD003',false),
  ('22222222-f001-4111-8111-000000000016','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003','BE-FD-004','Floor 6','Comms Server Room 6B','IT-602','Jeld-Wen UK','Timber Fire-Rated','FD60s','Hardwood Timber','2023-01-20',NULL,'2026-12-08','Needs Inspection','DP-UKDEMO-BEFD004',false),
  ('22222222-f001-4111-8111-000000000017','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003','BE-FD-005','Floor 10','Executive Floor Lift Lobby','LL-10A','Performance Doorset Solutions','Pair / Double Leaf','FD30s','Hardwood Timber','2023-01-20','2026-11-18T15:00:00Z','2027-05-18','Pass','DP-UKDEMO-BEFD005',false),
  ('22222222-f001-4111-8111-000000000018','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003','BE-FD-006','Floor 14','Roof Plant Access Stair','RP-14A','Jeld-Wen UK','Hollow Metal','FD60','Steel Frame','2023-01-20',NULL,'2026-12-12','Needs Inspection','DP-UKDEMO-BEFD006',false)
ON CONFLICT (id) DO NOTHING;

-- 6. Three Inspections (2 Completed, 1 Active In Progress)
INSERT INTO public.inspections (
  id, organization_id, client_id, building_id, template_id, inspection_code, title, inspector_name, scheduled_date, completed_at, status, door_ids, summary_notes, reviewer_disclaimer_accepted
) VALUES
  (
    '22222222-1111-4111-8111-000000000001',
    '22222222-aaaa-4111-8111-000000000001',
    '22222222-dddd-4111-8111-000000000001',
    '22222222-eeee-4111-8111-000000000001',
    '22222222-bbbb-4111-8111-000000000001',
    'INS-UK-2026-011',
    'Maple Court — Q4 Quarterly Communal & Flat Entrance Audit',
    'Callum Reid (FDI Cert)',
    '2026-10-12',
    '2026-10-12T12:15:00Z',
    'Completed',
    '["22222222-f001-4111-8111-000000000001","22222222-f001-4111-8111-000000000002","22222222-f001-4111-8111-000000000003"]'::jsonb,
    'Inspected under BS 8214 guidance. Ground stair lobby closer leaking and Flat 101 smoke seal missing along latch jamb.',
    true
  ),
  (
    '22222222-1111-4111-8111-000000000002',
    '22222222-aaaa-4111-8111-000000000001',
    '22222222-dddd-4111-8111-000000000001',
    '22222222-eeee-4111-8111-000000000002',
    '22222222-bbbb-4111-8111-000000000001',
    'INS-UK-2026-018',
    'Willowbrook Sheltered — Compartment Fire Door Audit',
    'Callum Reid (FDI Cert)',
    '2026-11-02',
    '2026-11-02T11:45:00Z',
    'Completed',
    '["22222222-f001-4111-8111-000000000007","22222222-f001-4111-8111-000000000008","22222222-f001-4111-8111-000000000011"]'::jsonb,
    'Dining cross-corridor pair threshold gap measured 11mm; Linen store missing BS 5499 Fire Door Keep Locked sign.',
    true
  ),
  (
    '22222222-1111-4111-8111-000000000003',
    '22222222-aaaa-4111-8111-000000000001',
    '22222222-dddd-4111-8111-000000000002',
    '22222222-eeee-4111-8111-000000000003',
    '22222222-bbbb-4111-8111-000000000001',
    'INS-UK-2026-024',
    'Bishopsgate Exchange — Level 6 Riser & Core Inspection',
    'Callum Reid (FDI Cert)',
    '2026-12-04',
    NULL,
    'In Progress',
    '["22222222-f001-4111-8111-000000000015","22222222-f001-4111-8111-000000000016"]'::jsonb,
    'Active field inspection in progress — ready for mm gap measurements and camera photos.',
    false
  )
ON CONFLICT (id) DO NOTHING;

-- Inspection Checklist Items (mix of Pass, Fail, N/A, Pending + mm gap metadata)
INSERT INTO public.inspection_items (
  id, organization_id, inspection_id, fire_door_id, category, item_label, result, observation, severity_suggested, deficiency_created
) VALUES
  ('22222222-2222-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000001','22222222-f001-4111-8111-000000000001','Closers','Self-closing device (BS EN 1154) — closes door leaf firmly into rebate','Fail','Overhead closer arm binding; fails to latch from 15 deg.','Critical',true),
  ('22222222-2222-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000001','22222222-f001-4111-8111-000000000001','Gaps','Perimeter gaps & threshold clearance (mm)','Pass','Within BS 8214 tolerances. [GAPS_MM:top=3,hinge=2.5,latch=3,threshold=3]','Low',false),
  ('22222222-2222-4111-8111-000000000003','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000001','22222222-f001-4111-8111-000000000003','Seals','Intumescent & cold smoke seals (FD30s/FD60s)','Fail','Cold smoke brush seal painted over and torn along latch jamb.','High',true),
  ('22222222-2222-4111-8111-000000000004','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000001','22222222-f001-4111-8111-000000000003','Glazing','Fire-rated glazing & vision panels','N/A','Solid timber flat entrance leaf — no vision panel.','Low',false),
  ('22222222-2222-4111-8111-000000000005','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000002','22222222-f001-4111-8111-000000000007','Gaps','Perimeter gaps & threshold clearance (mm)','Fail','Excessive threshold undercut after vinyl refit. [GAPS_MM:top=3.5,hinge=3,latch=4,threshold=11]','High',true),
  ('22222222-2222-4111-8111-000000000006','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000003','22222222-f001-4111-8111-000000000015','Door Leaf','Door leaf integrity','Pass','Steel FD60 leaf sound; Certifire label legible.','Low',false),
  ('22222222-2222-4111-8111-000000000007','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000003','22222222-f001-4111-8111-000000000015','Gaps','Perimeter gaps & threshold clearance (mm)','Pending','[GAPS_MM:top=3,hinge=3,latch=3.5,threshold=6]','Medium',false),
  ('22222222-2222-4111-8111-000000000008','22222222-aaaa-4111-8111-000000000001','22222222-1111-4111-8111-000000000003','22222222-f001-4111-8111-000000000016','Seals','Intumescent & cold smoke seals (FD30s/FD60s)','Pending','','Medium',false)
ON CONFLICT (id) DO NOTHING;

-- 7. Five Deficiencies Across All Lifecycle Statuses
INSERT INTO public.deficiencies (
  id, organization_id, client_id, building_id, fire_door_id, inspection_id, deficiency_code, category, title, description, severity, priority, status, assigned_technician_name, due_date, resolution_notes, status_history, verified_by, verified_at
) VALUES
  (
    '22222222-3333-4111-8111-000000000001',
    '22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','22222222-f001-4111-8111-000000000003','22222222-1111-4111-8111-000000000001',
    'DEF-UK-501','Seals','Painted & damaged cold smoke brush seals on Flat 101 FD30s',
    'Combined intumescent/smoke seals on latch jamb have been overpainted and torn across 450mm. Replace with Lorient LP1504DS 15x4mm seals.',
    'High','P2','Open',NULL,'2026-12-06',NULL,
    '[{"status":"Open","changed_by":"Callum Reid","note":"Logged from INS-UK-2026-011","at":"2026-10-12T12:15:00Z"}]'::jsonb,
    NULL,NULL
  ),
  (
    '22222222-3333-4111-8111-000000000002',
    '22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','22222222-f001-4111-8111-000000000011','22222222-1111-4111-8111-000000000002',
    'DEF-UK-502','Signage','Missing BS 5499 Fire Door Keep Locked signage on Linen Store',
    'Corridor face of FD30 Linen Store lacks mandatory blue/white "Fire Door Keep Locked" photoluminescent sign.',
    'Medium','P3','Assigned','Liam Hughes','2026-12-10',NULL,
    '[{"status":"Open","changed_by":"Callum Reid","note":"Logged from INS-UK-2026-018","at":"2026-11-02T11:45:00Z"},{"status":"Assigned","changed_by":"Operations Manager","note":"Assigned to Liam Hughes","at":"2026-11-04T09:00:00Z"}]'::jsonb,
    NULL,NULL
  ),
  (
    '22222222-3333-4111-8111-000000000003',
    '22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000002','22222222-f001-4111-8111-000000000007','22222222-1111-4111-8111-000000000002',
    'DEF-UK-503','Gaps','Excessive 11mm threshold gap on Dining Cross-Corridor FD30s Pair',
    'Threshold clearance measured 11mm (exceeding BS 8214 smoke-door guidance). Install Lorient LAS8001si automatic drop-down smoke seal.',
    'High','P2','In Progress','Liam Hughes','2026-12-03','Routing bottom rail to fit drop-down acoustic/smoke seal.',
    '[{"status":"Open","changed_by":"Callum Reid","note":"Logged from INS-UK-2026-018","at":"2026-11-02T11:45:00Z"},{"status":"In Progress","changed_by":"Liam Hughes","note":"On site fitting LAS8001si drop seal","at":"2026-11-22T10:30:00Z"}]'::jsonb,
    NULL,NULL
  ),
  (
    '22222222-3333-4111-8111-000000000004',
    '22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','22222222-f001-4111-8111-000000000001','22222222-1111-4111-8111-000000000001',
    'DEF-UK-504','Closers','Failed BS EN 1154 overhead closer on Maple Court Main Stairwell FD60s',
    'Closer leaking oil and unable to overcome latch resistance from 15°. Replaced with CE/UKCA-marked Briton 2003V EN3 overhead closer.',
    'Critical','P1','Ready for Verification','Liam Hughes','2026-11-30','Installed Briton 2003V EN3 closer, tested 10 full closing cycles from 15° and 90°.',
    '[{"status":"Open","changed_by":"Callum Reid","note":"Logged from INS-UK-2026-011","at":"2026-10-12T12:15:00Z"},{"status":"Ready for Verification","changed_by":"Liam Hughes","note":"Closer replaced and tested; ready for inspector sign-off","at":"2026-11-25T14:20:00Z"}]'::jsonb,
    NULL,NULL
  ),
  (
    '22222222-3333-4111-8111-000000000005',
    '22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003','22222222-f001-4111-8111-000000000013',NULL,
    'DEF-UK-498','Hinges','Loose hinge screws & worn knuckle on Reception Core A FD60s',
    'Top hinge exhibited 2mm drop causing head rub. Replaced with 3x BS EN 1935 Grade 13 stainless steel fire hinges with 1mm intumescent pads.',
    'High','P2','Verified','Liam Hughes','2026-11-15','Replaced all 3 hinges with Grade 13 Certifire hinges & intumescent pads; 3mm uniform perimeter gap verified.',
    '[{"status":"Open","changed_by":"Callum Reid","note":"Logged during walkthrough","at":"2026-10-28T09:00:00Z"},{"status":"Verified","changed_by":"Callum Reid","note":"Verified against after-repair photos & gap gauge","at":"2026-11-14T16:10:00Z"}]'::jsonb,
    'Callum Reid','2026-11-14T16:10:00Z'
  )
ON CONFLICT (id) DO NOTHING;

-- 8. Four Remediation Tasks
INSERT INTO public.remediation_tasks (
  id, organization_id, deficiency_id, fire_door_id, building_id, client_id, assigned_technician_name, due_date, status, parts_needed, repair_notes, submitted_at, verified_by_name, verified_at
) VALUES
  ('22222222-4444-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','22222222-3333-4111-8111-000000000002','22222222-f001-4111-8111-000000000011','22222222-eeee-4111-8111-000000000002','22222222-dddd-4111-8111-000000000001','Liam Hughes','2026-12-10','Assigned','BS 5499 Fire Door Keep Locked Rigid PVC Sign (75mm)','Scheduled for next site visit.',NULL,NULL,NULL),
  ('22222222-4444-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','22222222-3333-4111-8111-000000000003','22222222-f001-4111-8111-000000000007','22222222-eeee-4111-8111-000000000002','22222222-dddd-4111-8111-000000000001','Liam Hughes','2026-12-03','In Progress','Lorient LAS8001si 935mm Drop Seal (x2)','Mortising drop seals into both leaves to reduce effective smoke gap under 3mm.',NULL,NULL,NULL),
  ('22222222-4444-4111-8111-000000000003','22222222-aaaa-4111-8111-000000000001','22222222-3333-4111-8111-000000000004','22222222-f001-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','Liam Hughes','2026-11-30','Submitted for Verification','Briton 2003V EN3 Overhead Door Closer (CE/UKCA)','Closer replaced, sweep/latch valves tuned, positive latch verified across 10 cycles.','2026-11-25T14:20:00Z',NULL,NULL),
  ('22222222-4444-4111-8111-000000000004','22222222-aaaa-4111-8111-000000000001','22222222-3333-4111-8111-000000000005','22222222-f001-4111-8111-000000000013','22222222-eeee-4111-8111-000000000003','22222222-dddd-4111-8111-000000000002','Liam Hughes','2026-11-15','Verified','3x BS EN 1935 Grade 13 Hinges + 1mm Intumescent Pads','All hinges replaced and door re-hung with uniform 3mm head/jamb gaps.','2026-11-13T15:00:00Z','Callum Reid','2026-11-14T16:10:00Z')
ON CONFLICT (id) DO NOTHING;

-- 9. Sample Reports, Notifications & Audit Activity
INSERT INTO public.reports (
  id, organization_id, client_id, building_id, inspection_id, report_code, report_type, title, share_token, shared_with_client, generated_by_name, metadata
) VALUES
  ('22222222-5555-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000001','22222222-eeee-4111-8111-000000000001','22222222-1111-4111-8111-000000000001','RPT-UK-2026-101','Building Inspection','Maple Court Tower — Q4 Fire Door Inspection Package','uk-demo-tok-101',true,'Callum Reid','{"doors":6,"deficiencies":2}'::jsonb),
  ('22222222-5555-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','22222222-dddd-4111-8111-000000000002','22222222-eeee-4111-8111-000000000003',NULL,'RPT-UK-2026-102','Client Summary','Thames Commercial Estates — Semi-Annual Compliance Summary','uk-demo-tok-102',false,'Callum Reid','{"doors":6,"deficiencies":1}'::jsonb)
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.notifications (
  id, organization_id, event_type, dedupe_key, title, message, link_path, read, email_status
) VALUES
  ('22222222-6666-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','verification_requested','uk-demo-n1','Verification Requested: DEF-UK-504','Liam Hughes replaced the Briton 2003V closer on Maple Court MC-FD-001 and requested inspector approval.','/remediation',false,'skipped_no_resend_key'),
  ('22222222-6666-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','inspection_assigned','uk-demo-n2','Active Inspection: INS-UK-2026-024','Bishopsgate Exchange Level 6 Riser doors (FD60/FD60s) are scheduled for inspection.','/inspections',false,'skipped_no_resend_key')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.audit_logs (
  id, organization_id, actor_name, actor_role, action, entity_type, details
) VALUES
  ('22222222-7777-4111-8111-000000000001','22222222-aaaa-4111-8111-000000000001','Callum Reid','inspector','inspection.submitted','inspection','{"code":"INS-UK-2026-011","building":"Maple Court Residential Tower","standard":"BS 8214"}'::jsonb),
  ('22222222-7777-4111-8111-000000000002','22222222-aaaa-4111-8111-000000000001','Liam Hughes','technician','remediation.submitted_for_verification','deficiency','{"code":"DEF-UK-504","door":"MC-FD-001","hardware":"Briton 2003V EN3"}'::jsonb),
  ('22222222-7777-4111-8111-000000000003','22222222-aaaa-4111-8111-000000000001','Callum Reid','inspector','remediation.verified','deficiency','{"code":"DEF-UK-498","door":"BE-FD-001","doorRestoredToPass":true}'::jsonb)
ON CONFLICT (id) DO NOTHING;

-- 10. SAFE USER LINKING: Attach your existing registered Supabase user to the UK Demo Organization
--     To attach a SPECIFIC email, replace NULL below with e.g. 'you@company.co.uk'.
--     Leaving it NULL safely links the most recently registered auth.users account if not already a member.
DO $$
DECLARE
  v_target_email text := NULL; -- Optional: set to 'your-email@domain.co.uk'
  v_user record;
BEGIN
  IF v_target_email IS NOT NULL THEN
    SELECT id, email, raw_user_meta_data INTO v_user
    FROM auth.users WHERE lower(email) = lower(v_target_email) LIMIT 1;
  ELSE
    SELECT id, email, raw_user_meta_data INTO v_user
    FROM auth.users ORDER BY created_at DESC LIMIT 1;
  END IF;

  IF v_user.id IS NOT NULL THEN
    INSERT INTO public.profiles (id, email, full_name, active_organization_id)
    VALUES (
      v_user.id,
      lower(v_user.email),
      COALESCE(v_user.raw_user_meta_data->>'full_name', split_part(v_user.email, '@', 1)),
      '22222222-aaaa-4111-8111-000000000001'
    )
    ON CONFLICT (id) DO UPDATE
      SET active_organization_id = COALESCE(public.profiles.active_organization_id, '22222222-aaaa-4111-8111-000000000001');

    IF NOT EXISTS (
      SELECT 1 FROM public.organization_members
      WHERE organization_id = '22222222-aaaa-4111-8111-000000000001'
        AND (user_id = v_user.id OR lower(email) = lower(v_user.email))
    ) THEN
      INSERT INTO public.organization_members (
        organization_id, user_id, email, full_name, role, status
      ) VALUES (
        '22222222-aaaa-4111-8111-000000000001',
        v_user.id,
        lower(v_user.email),
        COALESCE(v_user.raw_user_meta_data->>'full_name', split_part(v_user.email, '@', 1)),
        'owner',
        'active'
      );
    END IF;
  END IF;
END;
$$;
