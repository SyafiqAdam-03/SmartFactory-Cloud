# Smart Factory — cloud copy

[![Version](https://img.shields.io/github/v/tag/SyafiqAdam-03/smart-factory-cloud?label=version&color=0e8a16)](https://github.com/SyafiqAdam-03/smart-factory-cloud/tags)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Supabase-3ECF8E?logo=supabase&logoColor=white)](#)

Supabase project that mirrors the MongoDB data of the **Smart Factory Quality
& Inventory Ecosystem**, a UTHM final-year project (BBN31704 / BBN31804).

**This is a copy, not the source of truth.** MongoDB on the IRIV is
authoritative. If the cloud is wrong, rebuild it from Mongo never the
other way round.

> **Part of a three-repository project**
> [`smart-factory-nodered`](https://github.com/SyafiqAdam-03/smart-factory-nodered) ·
> [`smart-factory-local`](https://github.com/SyafiqAdam-03/smart-factory-local) ·
> [`smart-factory-cloud`](https://github.com/SyafiqAdam-03/smart-factory-cloud)

```text
IRIV: MongoDB  --(supabase.js, on every write)-->  Supabase tables
                                                + storage bucket
```

## System architecture

![System architecture](docs/workflow.svg)

The end-to-end workflow, including the quality gate, the photo upload path and
the role matrix, is in [docs/WORKFLOW.md](docs/WORKFLOW.md).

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
Migrating needs a newer Node and supabase-js a separate job, not a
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

`schema.sql` ends by enabling RLS on all five tables — that is the original
author's intent, and it is what the file does if you run it.

On the live project, though, RLS on `deliveries` was enabled once and then
**switched off by an unknown person**, and four unknown empty tables exist
there. So re-running `schema.sql` will change the current state.

That is safe for the API, which connects with the `service_role` key and
therefore bypasses RLS. It is **not** safe if anything else reads these
tables with the anon key. Confirm with the team first.
`indexes.sql` never touches RLS and is safe to run at any time.

## Table names collide with the teammates' schema

The Flutter app repository ships its own Supabase schema at
`smart_factory_app/supabase/schema.sql` (582 lines). It also defines
`public.deliveries`, `public.inspections` and `public.audit_logs`, with
completely different columns:

| | This repo (IRIV mirror) | Teammates' app schema |
|---|---|---|
| `deliveries` PK | `mongo_id text` | `id uuid default gen_random_uuid()` |
| delivery number | `batch_no` | `batch_number` |
| item | `product_name`, `product_type` | `material`, `material_code`, `material_specs` |
| `inspections` PK | `mongo_id text` | `id uuid default gen_random_uuid()` |

A Postgres schema cannot hold both shapes under one name. If the IRIV's
`SUPABASE_URL` points at the same project the app uses, then every
`supabase.js` upsert fails with *"column mongo_id does not exist"*, the
record stays `synced:false`, and `POST /api/sync/retry` never clears it.
**It fails quietly** — `sync()` catches the error and only logs a warning.

**Status: resolved 2026-12-06 — they are separate projects.** The IRIV
mirrors into its own Supabase project; the teammates' app and dashboard use
a different one. There is no collision today and the sync is unaffected.

The risk only appears if the two are ever merged, or if someone runs the
app's `schema.sql` against the IRIV project. Don't. If the mirror ever has to
share a project, rename its tables (e.g. `iriv_deliveries`) and update `map`
in `backend/supabase.js` to match — never drop the teammates' tables.

**Consequence worth remembering:** because the projects are separate, the
Flutter app and the React dashboard cannot see IRIV data by reading Supabase.
They have to call the IRIV API. That is the whole point of the handover
documents, and it is the work that remains.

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
| `schema.sql` | **the original file**, restored 2026-12-06 from the project source (`smart-factory/backend/schema.sql`, dated 2026-11-10), byte-for-byte. Creates missing tables only; does not migrate columns. |
| `indexes.sql` | optional indexes for the API's queries. Idempotent, RLS-neutral. |
| `.gitignore` | keeps keys, dumps and local tooling out of the repo |

No keys, no `.env`, no connection strings in this repository.

## Versioning

Releases are tagged `vMAJOR.MINOR.PATCH`; the history is in
[CHANGELOG.md](CHANGELOG.md).
