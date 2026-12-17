// Synthetic demo seed. Run with:  sf apex run --file scripts/seed.apex --target-org <demo-org-alias>
// Anonymous Apex cannot declare classes, so guards throw IllegalStateException directly.
// Refuses to run unless the org is a sandbox or Developer Edition, and refuses to run if
// DEMO data already exists. Expected targets (NOT results): 100 accounts, 100 contacts,
// 150 opportunities, 50 products, 60 quotes, 200 activities, 60 cases, 3 settings, 10 territory rules.
// Real counts are recorded only from an actual run; see docs/STATUS.md.

Organization org = [SELECT IsSandbox, OrganizationType FROM Organization LIMIT 1];
if (!org.IsSandbox && org.OrganizationType != 'Developer Edition') {
    throw new IllegalStateException('Refusing to seed: target is not a sandbox or Developer Edition org.');
}
if ([SELECT COUNT() FROM Account WHERE Name LIKE 'DEMO %'] > 0) {
    throw new IllegalStateException('Refusing to seed: DEMO accounts already exist. Run scripts/reset.apex first.');
}

String[] regions = new String[]{'North', 'South', 'East', 'West', 'Central'};
String[] statuses = new String[]{'Prospect', 'Active', 'At Risk', 'Churned'};
String[] stages = new String[]{'Prospecting', 'Qualification', 'Proposal', 'Negotiation', 'Closed Won', 'Closed Lost'};
String[] families = new String[]{'Software', 'Hardware', 'Services', 'Support'};
String[] types = new String[]{'Call', 'Email', 'Meeting', 'Note'};
String[] priorities = new String[]{'Low', 'Medium', 'High'};

// Products (50); product 50 is inactive so the "inactive product" path has real data.
List<Product_Catalog__c> products = new List<Product_Catalog__c>();
for (Integer i = 1; i <= 50; i++) {
    String num = (i < 10 ? '00' : (i < 100 ? '0' : '')) + i;
    Integer fam = Math.mod(i, 4);
    products.add(new Product_Catalog__c(
        Name = 'DEMO Product ' + num,
        SKU__c = 'DEMO-SKU-' + num,
        List_Price__c = 100 * i,
        Active__c = (i != 50),
        Family__c = families[fam]
    ));
}
insert products;

// Accounts (100)
List<Account> accts = new List<Account>();
for (Integer i = 1; i <= 100; i++) {
    String num = (i < 10 ? '00' : (i < 100 ? '0' : '')) + i;
    Integer ri = Math.mod(i, 5);
    Integer si = Math.mod(i, 4);
    accts.add(new Account(
        Name = 'DEMO Customer ' + num,
        Region__c = regions[ri],
        Customer_Status__c = statuses[si],
        Health_Score__c = 40 + Math.mod(i * 7, 50),
        Phone = '555-0' + (100 + i)
    ));
}
insert accts;

// Contacts (one per account, synthetic example.test addresses)
List<Contact> contacts = new List<Contact>();
for (Integer i = 0; i < accts.size(); i++) {
    contacts.add(new Contact(
        AccountId = accts[i].Id,
        FirstName = 'Demo',
        LastName = 'Contact ' + (i + 1),
        Email = 'demo.contact' + (i + 1) + '@example.test',
        Title = 'Operations Lead'
    ));
}
insert contacts;

// Opportunities (150)
List<Opportunity> opps = new List<Opportunity>();
for (Integer i = 1; i <= 150; i++) {
    Integer si = Math.mod(i, 6);
    opps.add(new Opportunity(
        Name = 'DEMO Opp ' + i,
        AccountId = accts[Math.mod(i, accts.size())].Id,
        StageName = stages[si],
        Amount = 5000 + (i * 350),
        CloseDate = Date.today().addDays(Math.mod(i, 180) - 30),
        Probability = 10 + Math.mod(i, 9) * 10
    ));
}
insert opps;

// Quotes (first 60 opportunities); status and discount set by the rules, lines via trigger
List<Quote__c> quotes = new List<Quote__c>();
for (Integer i = 0; i < 60; i++) {
    quotes.add(new Quote__c(
        Opportunity__c = opps[i].Id,
        Account__c = opps[i].AccountId,
        Status__c = 'Draft',
        Discount_Pct__c = 0,
        Subtotal__c = 0,
        Total__c = 0,
        Valid_Until__c = Date.today().addDays(30)
    ));
}
insert quotes;
List<Quote_Line__c> lines = new List<Quote_Line__c>();
for (Integer i = 0; i < quotes.size(); i++) {
    Product_Catalog__c p = products[Math.mod(i, 49)];
    Integer qty = 1 + Math.mod(i, 5);
    lines.add(new Quote_Line__c(
        Quote__c = quotes[i].Id,
        Product__c = p.Id,
        Quantity__c = qty,
        Unit_Price__c = p.List_Price__c,
        Line_Total__c = p.List_Price__c * qty
    ));
}
insert lines;

// Activities (200)
List<Activity_Log__c> acts = new List<Activity_Log__c>();
for (Integer i = 0; i < 200; i++) {
    Integer ti = Math.mod(i, 4);
    acts.add(new Activity_Log__c(
        Account__c = accts[Math.mod(i, accts.size())].Id,
        Type__c = types[ti],
        Subject__c = 'DEMO activity ' + (i + 1),
        Details__c = 'Synthetic activity record for demonstration.',
        Activity_Date__c = System.now().addDays(-Math.mod(i, 60))
    ));
}
insert acts;

// Cases (60): 40 open, 20 closed
List<Case> cases = new List<Case>();
for (Integer i = 0; i < 60; i++) {
    Integer pi = Math.mod(i, 3);
    cases.add(new Case(
        AccountId = accts[Math.mod(i, accts.size())].Id,
        Subject = 'DEMO case ' + (i + 1),
        Status = (i < 40) ? 'New' : 'Closed',
        Priority = priorities[pi]
    ));
}
insert cases;

// Settings (defaults; the seed only inserts keys that do not yet exist)
insert new List<App_Setting__c>{
    new App_Setting__c(Name = 'DISCOUNT_APPROVAL_THRESHOLD', Value__c = '15'),
    new App_Setting__c(Name = 'MAX_SEARCH_ROWS', Value__c = '50'),
    new App_Setting__c(Name = 'HIGH_VALUE_THRESHOLD', Value__c = '100000')
};

// Territory rules (10)
List<Territory_Rule__c> rules = new List<Territory_Rule__c>();
for (Integer i = 0; i < 10; i++) {
    rules.add(new Territory_Rule__c(
        Name = 'DEMO Rule ' + (i + 1),
        Region__c = regions[Math.mod(i, 5)],
        Min_Revenue__c = i * 100000,
        Max_Revenue__c = (i + 1) * 100000
    ));
}
insert rules;

System.debug('SEED COMPLETE: accounts=' + accts.size() + ' contacts=' + contacts.size() +
             ' opps=' + opps.size() + ' products=' + products.size() + ' quotes=' + quotes.size() +
             ' lines=' + lines.size() + ' activities=' + acts.size() + ' cases=' + cases.size() +
             ' rules=' + rules.size());
