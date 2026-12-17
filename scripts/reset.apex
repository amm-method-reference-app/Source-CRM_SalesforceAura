// Demo reset. Deletes ONLY records whose Name begins "DEMO " in a Developer Edition or sandbox org.
// Requires typing the exact phrase below. Do not run against any shared or production org.
// Run:  sf apex run --file scripts/reset.apex --target-org <demo-org-alias>
String confirmation = 'RESET DEMO DATA';
// Edit this constant to the exact phrase before running; an empty or wrong phrase aborts.
String typed = '';
if (typed != confirmation) {
    throw new IllegalArgumentException('Reset aborted: type the exact confirmation phrase in the script.');
}
Organization org = [SELECT IsSandbox, OrganizationType FROM Organization LIMIT 1];
if (!org.IsSandbox && org.OrganizationType != 'Developer Edition') {
    throw new IllegalArgumentException('Refusing reset: target is not a sandbox or Developer Edition org.');
}
delete [SELECT Id FROM Activity_Log__c WHERE Account__r.Name LIKE 'DEMO %'];
delete [SELECT Id FROM Case WHERE Account.Name LIKE 'DEMO %'];
delete [SELECT Id FROM Quote__c WHERE Account__r.Name LIKE 'DEMO %'];
delete [SELECT Id FROM Opportunity WHERE Name LIKE 'DEMO %'];
delete [SELECT Id FROM Contact WHERE LastName LIKE 'Contact %' AND Account.Name LIKE 'DEMO %'];
delete [SELECT Id FROM Account WHERE Name LIKE 'DEMO %'];
delete [SELECT Id FROM Product_Catalog__c WHERE Name LIKE 'DEMO %'];
delete [SELECT Id FROM Territory_Rule__c WHERE Name LIKE 'DEMO %'];
System.debug('RESET COMPLETE');
