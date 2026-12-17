# Bring-up guide (for a runnable environment)

Goal: compile and run this source in a Salesforce **Developer Edition** org (free, from
Salesforce's official signup) and send back the first real error output.

## Prerequisites (official downloads only)

1. A Salesforce Developer Edition org from the official signup page (use your own details).
2. Salesforce CLI (`sf`) from the official Salesforce download page. Node.js 18+ is required by
   the CLI (https://developer.salesforce.com/tools/salesforcecli). This machine has Node v24.15.0.
3. Optional: VS Code with the Salesforce extensions, for reading errors.

## Steps

```powershell
# 1. Authorize the demo org (opens a browser; use your own login)
sf org login web --alias crm-demo --set-default

# 2. Validate and deploy metadata and Apex (test run included)
cd "C:\Users\GurmeetSingh\Desktop\Claude Method\Source-CRM_SalesforceAura2015"
sf project deploy start --source-dir force-app --target-org crm-demo --test-level RunLocalTests

# 3. Assign the user permission set to the demo user (manager set for approvals and admin)
sf org assign permset --name CRM_User --target-org crm-demo
sf org assign permset --name CRM_Manager --target-org crm-demo

# 4. Seed synthetic data (refuses non-demo orgs and existing DEMO data)
sf apex run --file scripts/seed.apex --target-org crm-demo

# 5. Re-run LOC count
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/count-loc.ps1
```

## Likely failure points

- Deploy fails on Aura syntax or an attribute not valid for API 34.0 (for example `ui:` tags).
- Apex compile errors from SOQL field names that differ from the object metadata.
- Permission set `classAccesses` referencing a class not yet deployed.
- Seed `IllegalStateException` if the org is not Developer Edition or sandbox.
- Lookup fields on `Account` require `Account.object` deployment before fields are referenced.

## What to send back

Send the **first** full error text from step 2 or step 4 (the `sf` output, not a summary), and
the `sf --version` output. Fixes will be made against that output.

## Not covered

No browser UI test or desktop acceptance has been written. After a successful deploy, log in as
the demo user and open each navigation tab to record which screens work.
