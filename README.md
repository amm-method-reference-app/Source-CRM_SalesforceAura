# Source-CRM_SalesforceAura2015

**Source-complete, not run.** This is a synthetic, non-production CRM / Sales / Customer Management
sample for Salesforce **Aura / Lightning Components** with **Apex**, targeting the 2005-2015 era
profile (API version 34.0, Winter '16 / Summer '15 era). Nothing in this project has been compiled,
deployed, or executed. See [docs/STATUS.md](docs/STATUS.md) for the verification table.

## What has and has not happened

| Step | State |
| --- | --- |
| Source written (Apex, Aura, metadata, seed/reset scripts) | Done |
| Aura JavaScript syntax-checked with `node --check` (17 files) | Statically checked, passed |
| Apex compiled in a Salesforce org | **Not run** (no org, no Salesforce CLI on this machine) |
| Apex tests executed | **Not run** |
| Seed script executed, record counts measured | **Not run** |
| Desktop / browser UI exercised | **Not run** |
| LOC measurement | Measured by `scripts/count-loc.ps1` (see STATUS) |

## Why it cannot run here

Aura components and Apex execute only inside a hosted Salesforce org. This machine has no
`sf` / `sfdx` CLI and no org, and web search was unavailable while researching, so the
2014-2015 vendor pages could only be partly confirmed. A route to a runnable environment is in
[docs/BRING-UP.md](docs/BRING-UP.md).

## Layout

- `force-app/main/default/classes/` - Apex services (business rules), thin Aura controllers, tests
- `force-app/main/default/triggers/` - account defaults, quote-line totals
- `force-app/main/default/aura/` - Aura application, shell, screens, reusable table and events
- `force-app/main/default/objects/`, `permissionsets/` - custom objects, fields, roles
- `scripts/seed.apex`, `scripts/reset.apex` - synthetic seed and guarded reset (anonymous Apex)
- `scripts/count-loc.ps1` - reproducible line counter
- `docs/` - design contract, status, bring-up guide, usage/summary pages
- `sfdx-project.json` - Salesforce DX project (source API 34.0)

## Scope implemented in source

- Customers: search (bounded), detail, create/update with duplicate check, health score
- Quotes: create, add lines (catalog price, quantity > 0), discount with approval threshold,
  manager approve/reject, acceptance, expiry batch
- Pipeline: stage rules (one step forward or to closed; closed cannot reopen), summary
- Reports: top accounts, pipeline CSV with RFC-4180 escaping
- Admin: settings, audit search, job runs (stale opportunities, quote expiry)
- Security: manager permission set, trusted-boundary checks in `SecurityService`, audit entries

Not implemented (see STATUS): banking, documents/correspondence, tasks/diaries, payment plans,
multi-currency, real email, external integrations, and the 10,000-line target.

## Safety

Synthetic data only, `example.test` addresses, no credentials in source. Seed and reset refuse
production-type orgs. Do not point these scripts at a shared or production org.
