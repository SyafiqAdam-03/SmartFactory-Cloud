-- Run this once in Supabase: SQL Editor -> New query -> paste -> Run
create table if not exists deliveries (
  mongo_id text primary key, batch_no text, sku text, product_name text, product_type text,
  supplier text, qty int, bad_sector_count int, thermal_peak_c numeric, throttle_events int,
  status text, fail_reasons text, review_note text, created_at timestamptz, updated_at timestamptz);

create table if not exists production (
  mongo_id text primary key, machine_id text, shift text, units_produced int,
  units_defective int, defect_type text, created_at timestamptz);

create table if not exists inventory (
  mongo_id text primary key, item_code text, item_name text, location text,
  stock_qty int, reorder_level int, updated_at timestamptz);

create table if not exists inspections (
  mongo_id text primary key, serial text, batch_no text, machine_id text, inspector text,
  result text, defect_category text, photo_url text, notes text, created_at timestamptz);

create table if not exists audit_logs (
  mongo_id text primary key, actor text, action text, entity text, entity_id text,
  detail jsonb, created_at timestamptz);

-- Only the API (service key) may touch these tables
alter table deliveries enable row level security;
alter table production enable row level security;
alter table inventory enable row level security;
alter table inspections enable row level security;
alter table audit_logs enable row level security;

-- Public bucket for defect photos
insert into storage.buckets (id, name, public) values ('defect-photos', 'defect-photos', true)
on conflict (id) do nothing;

notify pgrst, 'reload schema';
