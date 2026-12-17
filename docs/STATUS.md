# Status

Last updated: 2026-12-16 (UTC). Labels: **Verified by execution** (recorded command and result),
**Statically checked** (named check and its limits), **Not run**.

## Verification

| Check | State | Result / limit |
| --- | --- | --- |
| Aura JavaScript syntax (`node --check`) | Statically checked | 17 files, 0 failures. Parse only; does not prove the framework accepts them. |
| Aura server calls vs `@AuraEnabled` methods | Statically checked | Grep-based. Four flagged names were confirmed `@AuraEnabled`; the grep missed them. Not a compiler check. |
| Aura `controller=` and `<c:...>` references | Statically checked | All referenced components exist; controllers listed in code. |
| Apex compile | **Not run** | Needs a Salesforce org and `sf` CLI. |
| Apex tests (`QuoteServiceTest`, 6 methods) | **Not run** | Not executed. |
| Seed (`scripts/seed.apex`) | **Not run** | Expected targets only: 100 accounts, 100 contacts, 150 opportunities, 50 products, 60 quotes, 200 activities, 60 cases, 3 settings, 10 territory rules. These are targets, not results. |
| Reset (`scripts/reset.apex`) | **Not run** | Confirmation phrase is an empty placeholder; the script aborts until edited. |
| Desktop / UI | **Not run** | No browser or org session. |
| Restart persistence, rollback, concurrency | **Not run** | Not tested. |

## Size (measured)

Command: `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/count-loc.ps1`
(measured 2026-12-16 UTC, after the last edit).

- Application code (Apex + Aura JavaScript/CSS, excluding tests): **1,207** nonblank, non-comment lines
- Tests (`QuoteServiceTest.cls`): **78** code lines
- Application + tests: **1,285** code lines
- Markup (Aura `.cmp`/`.app`/`.evt`), reported separately: **254** code lines
- Design/metadata (`Account.object`), reported separately: **43** code lines

The default reference target was 8,500-11,500 lines. **This project is about 13% of that
target.** It is not padded. The gap is real: banking, documents, tasks, payment plans,
reinsurance, and most reporting variants are not built. The target was not met and is not claimed.

## Implemented and tested-in-source only

Customers (search, detail, save with duplicate check, health score), quotes (create, lines,
discount and approval, acceptance, expiry), pipeline (stage rules), reports (top accounts, CSV),
admin (settings, audit search, two batch jobs), and audit logging. Each is written end to end
from Aura through controller and service to SOQL/DML, but none has been executed.

## Known limitations and open defects

- Nothing has been compiled or run. Compile errors are likely; the first real compiler output
  should replace this document's guesses.
- `CRMApp.app` is a standalone `aura:application` hosting `CRMShell`. Deployment as a Lightning Tab
  or another container was not decided and is not verified.
- `QuoteBuilder` takes raw record Ids typed by the user; no lookup picker exists.
- Health score logic is simplified and computed on demand, not from a scheduled batch.
- `HealthScoreBatch` and `CRMScheduler` named in the design contract are not implemented.
- `LeadService`, `CaseService` and `Territory` assignment in the design contract are not implemented.
- Passwords: Salesforce handles identity; no application-level password storage exists. Session
  and lockout requirements do not apply and are recorded as a deviation.
- Direct write access to the org bypasses every check in this application.
- Non-production training system. Do not connect it to real customer data.
