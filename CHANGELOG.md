# Changelog

All notable changes to this repository are documented here.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2026-12-06

First tagged release.

### Added

- `schema.sql` — the **original** table definitions, restored byte for byte
  from the project source (`smart-factory/backend/schema.sql`, dated
  2026-11-10). Creates `deliveries`, `production`, `inventory`, `inspections`
  and `audit_logs`, enables row-level security on all five, creates the public
  `defect-photos` bucket and reloads the PostgREST schema cache.
- `indexes.sql` — optional, idempotent indexes for the queries the API
  actually runs. Never touches RLS.
- README covering the rebuild runbook, credentials policy, RLS state, known
  incidents and the tables owned by teammates.

### Notes

- The IRIV mirror and the teammates' app use **separate** Supabase projects,
  so there is no table-name collision. This was verified on 2026-12-06; the
  reasoning is recorded in the README in case it is ever questioned.
- An earlier reconstruction of the schema was written first and then replaced
  by the original file once it was found on the laptop.

[Unreleased]: https://github.com/SyafiqAdam-03/smart-factory-cloud/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/SyafiqAdam-03/smart-factory-cloud/releases/tag/v1.0.0
