-- ============================================================
-- Smart Factory - Supabase mirror tables
-- ------------------------------------------------------------
-- RECONSTRUCTED on 2026-12-06 from backend/models.js and
-- backend/supabase.js (the original schema.sql was not on the
-- IRIV and could not be found on the laptop).
--
-- This is NOT byte-identical to the original file. It creates the
-- same tables and column names the API actually writes. If the
-- original schema.sql turns up, replace this file with it.
--
-- Safe to re-run: it only creates MISSING tables and indexes.
-- It never drops or alters existing tables.
--
-- MongoDB on the IRIV is the source of truth. These tables are a
-- read-only mirror for the cloud copy. mongo_id is the Mongo _id.
-- ============================================================

create table if not exists deliveries (
  mongo_id          text primary key,
  batch_no          text not null,
  sku               text,
  product_name      text,
  product_type      text,            -- 'HDD' | 'SSD'
  supplier          text,
  qty               integer,
  bad_sector_count  integer,         -- HDD test
  thermal_peak_c    numeric,         -- SSD test
  throttle_events   integer,         -- SSD test
  status            text,            -- pending | passed | quarantined | released
  fail_reasons      text,            -- joined with '; '
  review_note       text,
  created_at        timestamptz,
  updated_at        timestamptz
);

create index if not exists deliveries_batch_no_idx on deliveries (batch_no);
create index if not exists deliveries_status_idx   on deliveries (status);
create index if not exists deliveries_created_idx  on deliveries (created_at desc);

create table if not exists production (
  mongo_id        text primary key,
  machine_id      text,
  shift           text,              -- 'A' | 'B' | 'C'
  units_produced  integer,
  units_defective integer,
  defect_type     text,
  created_at      timestamptz
);

create index if not exists production_machine_idx on production (machine_id);
create index if not exists production_created_idx on production (created_at desc);

create table if not exists inventory (
  mongo_id      text primary key,
  item_code     text not null,
  item_name     text,
  location      text,
  stock_qty     integer,
  reorder_level integer,
  updated_at    timestamptz
);

create index if not exists inventory_item_code_idx on inventory (item_code);

create table if not exists inspections (
  mongo_id        text primary key,
  serial          text not null,
  batch_no        text,
  machine_id      text,
  inspector       text,
  result          text,              -- 'pass' | 'fail'
  defect_category text,
  photo_url       text,
  notes           text,
  created_at      timestamptz
);

create index if not exists inspections_serial_idx  on inspections (serial);
create index if not exists inspections_batch_idx   on inspections (batch_no);
create index if not exists inspections_created_idx on inspections (created_at desc);

create table if not exists audit_logs (
  mongo_id   text primary key,
  actor      text,
  action     text,                   -- AUTO_PASS | AUTO_QUARANTINE | ...
  entity     text,
  entity_id  text,
  detail     jsonb,
  created_at timestamptz
);

create index if not exists audit_logs_entity_idx  on audit_logs (entity_id);
create index if not exists audit_logs_created_idx on audit_logs (created_at desc);

-- ------------------------------------------------------------
-- Storage bucket for defect photos
-- ------------------------------------------------------------
-- backend/supabase.js uploads to the bucket named by
-- SUPABASE_BUCKET (default 'defect-photos') and reads back a
-- PUBLIC url, so the bucket must be public. Wrapped in an
-- exception handler: if the storage schema is not reachable from
-- the SQL editor on your plan, this is skipped instead of failing
-- the whole script. Create it by hand in that case:
--   Storage -> New bucket -> defect-photos -> Public = ON
do $$
begin
  insert into storage.buckets (id, name, public)
  values ('defect-photos', 'defect-photos', true)
  on conflict (id) do nothing;
exception when others then
  raise notice 'Skipped storage bucket creation: %', sqlerrm;
end $$;

-- ------------------------------------------------------------
-- Row-level security
-- ------------------------------------------------------------
-- Intentionally NOT enabled here. RLS on deliveries was turned on
-- once and later turned off by an unknown person; four unknown
-- empty tables also exist in the project. Do not enable RLS until
-- that is resolved and the team confirms the apps never query
-- Supabase directly (they must use the API).
--
-- alter table deliveries enable row level security;
-- alter table production enable row level security;
-- alter table inventory  enable row level security;
-- alter table inspections enable row level security;
-- alter table audit_logs  enable row level security;

-- ------------------------------------------------------------
-- Not ours - do not touch (owned by teammates)
--   profiles, app_preferences, inventory_items, qc_inspections
-- ------------------------------------------------------------
