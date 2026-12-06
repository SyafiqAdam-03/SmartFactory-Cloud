# Smart Factory — cloud copy (Supabase)

Supabase project that mirrors the MongoDB data of the Smart Factory
Quality & Inventory Ecosystem (BBN31704 / BBN31804).

**This is a copy, not the source of truth.** MongoDB on the IRIV is
authoritative. If the cloud is wrong, rebuild it from Mongo — never the
other way round.

```
IRIV: MongoDB  --(supabase.js, on every write)-->  Supabase tables
                                                + storage bucket
```

## Project facts

- Region: Tokyo, free plan.
- **Free projects pause when unused.** A paused project returns
  "Project must be healthy". Check it is healthy before demoing.
- Storage bucket: `defect-photos` (public URLs used by the apps).

## Tables

Created from `schema.sql`. Column names are snake_case; the primary key is
`mongo_id` (the Mongo `_id` as text), so writes are idempotent upserts.

| Table | Mirrors |
|---|---|
| `deliveries` | deliveries |
| `production` | productions |
| `inventory` | inventories |
| `inspections` | inspections |
| `audit_logs` | auditlogs |

`schema.sql` only creates **missing** tables. It does not migrate columns.
When the Delivery model changed, the `deliveries` table was dropped and
recreated by hand — expect to do that again if the model changes.

## Credentials

The API uses the **legacy `service_role` key** (starts with `eyJ`).
The newer `sb_secret_...` keys gave "violates row-level security" errors
with supabase-js ~2.45 on Node 18.

Supabase has announced that legacy keys will be retired in early 2027.
Migrating needs a newer Node and supabase-js — a separate job, not a
5-minute change on this device.

Never commit the key. It lives only in the IRIV's `backend/.env`.

## Rebuilding the cloud copy

Run these on the IRIV:

```bash
# 1. mark every record as unsynced (native collection, bypasses the
#    append-only AuditLog model)
docker exec -i mongo mongo smartfactory --quiet < ~/resync.js

# 2. push them (asks for the manager password)
bash ~/sync.sh

# 3. check what is still pending
bash ~/check.sh
```

`POST /api/sync/retry` does **not** resend audit-log entries.

## Row-level security

RLS is currently **OFF** on `deliveries` — it was enabled once, then
someone disabled it. Four unknown empty tables also exist in the project.

Do not re-enable RLS until the team has confirmed who created those tables
and who disabled it. The intended design is that the apps never touch
Supabase at all, only the API.

## Tables that are NOT ours

These belong to teammates and must not be modified or dropped:

- `profiles`
- `app_preferences`
- `inventory_items`
- `qc_inspections`

## Known incidents

- DLV-8001 and DLV-8002 once disappeared from the cloud while MongoDB
  still had `synced:true`. Cause never found. `resync.js` + `sync.sh`
  restored them.
- The free plan paused the project once, which looked like a sync failure.

## Files

| File | Purpose |
|---|---|
| `schema.sql` | table definitions, safe to re-run (creates missing only) |
| `docs/` | runbook notes, incident log |

No keys, no `.env`, no connection strings in this repository.
