-- ============================================================
-- Optional indexes for the Smart Factory Supabase mirror
-- ------------------------------------------------------------
-- schema.sql is the ORIGINAL file from the project source and
-- deliberately contains no indexes. This file adds the indexes
-- the API's own queries actually need, as a separate, optional
-- step. Run it after schema.sql if you want them.
--
-- Safe to re-run: every statement is "create index if not
-- exists". It never drops, alters or renames anything, and it
-- never touches row-level security.
-- ============================================================

-- deliveries: filtered by batch, listed by status, sorted by date
create index if not exists deliveries_batch_no_idx on deliveries (batch_no);
create index if not exists deliveries_status_idx   on deliveries (status);
create index if not exists deliveries_created_idx  on deliveries (created_at desc);

-- production: dashboard groups by machine and date
create index if not exists production_machine_idx on production (machine_id);
create index if not exists production_created_idx on production (created_at desc);

-- inventory: looked up by item code
create index if not exists inventory_item_code_idx on inventory (item_code);

-- inspections: searched by serial, by batch, and listed newest-first
create index if not exists inspections_serial_idx  on inspections (serial);
create index if not exists inspections_batch_idx   on inspections (batch_no);
create index if not exists inspections_created_idx on inspections (created_at desc);

-- audit_logs: the audit screen filters by entity and date
create index if not exists audit_logs_entity_idx  on audit_logs (entity_id);
create index if not exists audit_logs_created_idx on audit_logs (created_at desc);

notify pgrst, 'reload schema';
