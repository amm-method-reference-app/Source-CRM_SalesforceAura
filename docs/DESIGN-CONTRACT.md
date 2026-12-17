# Design contract (shared by all authors)

Project: fictional CRM / Sales / Customer Management on Salesforce Aura (Lightning Component framework), source-complete, NOT RUN.
Era profile: 2014-2015. Aura GA as "Lightning Components" in 2015 (Wikipedia, Salesforce page; vendor docs returned 403, web search unavailable). Use `sourceApiVersion` 34.0 (Summer '15 / Winter '16 era); Apex 34.0 syntax only: NO `with sharing` omitted, NO safe-navigation `?.`, NO `Database.query` bind maps beyond locals, NO Lightning Web Components, NO `@AuraEnabled(cacheable=true)`, NO `lightning:` base components newer than 2015 (use `ui:` namespace: ui:inputText, ui:button, ui:outputText, ui:inputSelect, ui:inputNumber, ui:inputDate, ui:inputTextArea; `force:` events: force:navigateToSObject, force:showToast is Winter '16 so use own `aura:event` for messages). Use `aura:iteration`, `aura:if`, `aura:handler`, `aura:registerEvent`, `$A.createComponent`, `$A.enqueueAction`. Controller/Helper/Renderer-less pattern (`Controller.js`, `Helper.js`, `.cmp`, `.css`, optional `.evt`, `.app`).
Never put real data; synthetic only. No credentials anywhere.

## Namespace/prefix
Components are in the default namespace `c`. Apex controllers end in `Controller`; services end in `Service`; tests end in `Test`.

## Custom objects (API names, all `__c`, standard Account/Contact/User used for customers)
Standard: Account (customer), Contact.
Custom:
- `Opportunity__c` NOT used; use standard Opportunity (StageName, Amount, CloseDate, AccountId, Probability).
- `Lead__c` NOT used; standard Lead.
- `Product_Catalog__c`: Name, SKU__c (Text 30, unique, external id), List_Price__c (Currency 16,2), Active__c (Checkbox), Family__c (Picklist: Software, Hardware, Services, Support)
- `Quote__c`: Name (Auto Number Q-{00000}), Opportunity__c (Lookup Opportunity), Account__c (Lookup Account), Status__c (Picklist: Draft, Pending Approval, Approved, Rejected, Accepted), Discount_Pct__c (Percent 5,2), Subtotal__c (Currency 16,2), Total__c (Currency 16,2), Valid_Until__c (Date), Approval_Comments__c (LongText 2000)
- `Quote_Line__c`: Quote__c (Master-Detail Quote__c), Product__c (Lookup Product_Catalog__c), Quantity__c (Number 8,0), Unit_Price__c (Currency 16,2), Line_Total__c (Currency 16,2)
- `Case_Note__c` NOT used; use standard Case (Subject, Status, Priority, AccountId, ContactId).
- `Activity_Log__c`: Name (Auto Number A-{00000}), Account__c (Lookup Account), Type__c (Picklist: Call, Email, Meeting, Note), Subject__c (Text 120), Details__c (LongText 2000), Activity_Date__c (DateTime)
- `Territory_Rule__c`: Name, Region__c (Text 40), Min_Revenue__c (Currency), Max_Revenue__c (Currency), Owner__c (Lookup User)
- `Audit_Entry__c`: Name (Auto Number AU-{00000}), Action__c (Text 60), Object_Name__c (Text 60), Record_Id__c (Text 18), Outcome__c (Picklist: Success, Denied, Error), Detail__c (LongText 1000), Actor__c (Lookup User)
- `App_Setting__c` (custom setting, hierarchy not used; list type): Name, Value__c (Text 255)  -- keys: DISCOUNT_APPROVAL_THRESHOLD (default 15), MAX_SEARCH_ROWS (default 50), HIGH_VALUE_THRESHOLD (default 100000)
Account custom fields: `Region__c` (Text 40), `Annual_Revenue_Band__c` (Picklist: Small, Mid, Enterprise), `Customer_Status__c` (Picklist: Prospect, Active, At Risk, Churned), `Health_Score__c` (Number 3,0).

## Apex public API (exact signatures, `@AuraEnabled` static)
AuditService (with sharing): `public static void log(String action, String objectName, Id recordId, String outcome, String detail)`
SettingsService: `public static Decimal getDecimal(String key, Decimal fallback)`; `public static Integer getInteger(String key, Integer fallback)`
SecurityService: `public static void requireCreate(Schema.SObjectType t)`, `requireUpdate`, `requireDelete`, `requireRead` (throws `SecurityService.AccessException`); `public static Boolean isManager()` (via custom permission/PermissionSet `CRM_Manager`)
CustomerService: `search(String term, String region, String status, Integer limitRows)` returns `List<Account>`; `getDetail(Id accountId)` returns `CustomerDetail` {Account account; List<Contact> contacts; List<Opportunity> opps; List<Case> cases; List<Activity_Log__c> activities}; `saveAccount(Account a)` returns Id (duplicate check by case-insensitive Name + Region); `computeHealthScore(Id accountId)` returns Integer 0-100 (rules: open cases deduct, recent activity adds, won opps add)
LeadService: `convert(Id leadId)` returns Id of new Account (uses Database.convertLead), `scoreLead(Lead l)` returns Integer, `assignByTerritory(Lead l)`
OpportunityService: `advanceStage(Id oppId, String newStage)` enforces allowed transitions Prospecting->Qualification->Proposal->Negotiation->Closed Won/Closed Lost (no skipping backwards from closed); `pipelineSummary()` returns `List<StageSummary>` {String stage; Integer count; Decimal amount}; `forecast(Date fromDate, Date toDate)` weighted by Probability
QuoteService: `createQuote(Id oppId)`; `addLine(Id quoteId, Id productId, Integer qty)` (price from catalog, qty>0); `applyDiscount(Id quoteId, Decimal pct)` (0-100; > threshold sets Pending Approval); `recalculate(Id quoteId)`; `decide(Id quoteId, Boolean approve, String comments)` (manager only, only from Pending Approval); `accept(Id quoteId)` (only Approved)
CaseService: `openCase(Id accountId, Id contactId, String subject, String priority)`; `escalate(Id caseId)`; `close(Id caseId, String resolution)`
ReportService: `topAccounts(Integer n)`; `pipelineCsv(Date fromDate, Date toDate)` returns String CSV with proper escaping (quote fields containing comma, quote, newline; double embedded quotes); `csvEscape(String s)`
Batch: `StaleOpportunityBatch` (Database.Batchable, flags opps with no activity > 30 days by creating Activity_Log__c note and setting Description), `HealthScoreBatch`, `QuoteExpiryBatch` (expires Quotes past Valid_Until__c), each `Schedulable` too via `CRMScheduler`.
Controllers (thin, @AuraEnabled, catch exceptions and rethrow `AuraHandledException` with safe message): CustomerController, LeadController, OpportunityController, QuoteController, CaseController, ReportController, AdminController (audit search `searchAudit(String action, String outcome, Integer limitRows)`, `runJob(String jobName)`, `getSettings()`, `saveSetting(String key, String value)`, `systemInfo()`).
Triggers: `AccountTrigger` (before insert/update: normalize name trim, default Customer_Status__c='Prospect'), `OpportunityTrigger` (after update: audit stage change), `QuoteLineTrigger` (after insert/update/delete: recalculate parent quote).
Test data: `TestDataFactory` (@isTest class) with `makeAccount`, `makeOpp`, `makeProduct`, `makeQuote`, `makeManagerUser`. Seed script: `scripts/seed.apex` (anonymous Apex, refuses to run if any Account with Name LIKE 'DEMO %' already exists or if org is not Sandbox/Developer/Scratch: check `[SELECT IsSandbox FROM Organization].IsSandbox` OR OrganizationType 'Developer Edition'; creates >=100 accounts named 'DEMO ...', >=150 opps, contacts, 50 products, quotes, cases, activities, 10 territory rules).

## Aura components (c:)
App: `CRMApp.app` (extends force:slds is NOT available pre-2015 Winter; use `<aura:application extends="force:slds">` only if documented; DEFAULT: plain `aura:application` with own CSS) hosting nav tabs: Dashboard, Customers, Leads, Pipeline, Quotes, Cases, Reports, Admin.
Components: `CRMShell` (nav, role-aware menu via `isManager`, user info), `Dashboard`, `CustomerSearch`, `CustomerDetail`, `CustomerEdit`, `LeadList`, `LeadConvert`, `PipelineBoard`, `OpportunityEdit`, `QuoteBuilder`, `QuoteApproval`, `CaseConsole`, `ReportView`, `AdminConsole`, `AuditLog`, `DataTable` (reusable, attribute `columns` and `rows`), `Message` (reusable banner), events `Navigate.evt` (attr target, recordId), `Notify.evt` (attr type, text).
Rules: every button disables during pending server call (duplicate-submit prevention) via attribute `busy`; show empty states; show error from `response.getError()[0].message`.
