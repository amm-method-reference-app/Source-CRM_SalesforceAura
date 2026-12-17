/**
 * Customer (Account) search, detail, save with duplicate check, and health score.
 */
public with sharing class CustomerService {

    public class CustomerDetail {
        @AuraEnabled public Account account;
        @AuraEnabled public List<Contact> contacts;
        @AuraEnabled public List<Opportunity> opps;
        @AuraEnabled public List<Case> cases;
        @AuraEnabled public List<Activity_Log__c> activities;
    }

    public class DuplicateException extends Exception {}

    /** Bounded search by name fragment, optional region and status. */
    public static List<Account> search(String term, String region, String status, Integer limitRows) {
        SecurityService.requireRead(Account.SObjectType);
        Integer maxRows = SettingsService.getInteger('MAX_SEARCH_ROWS', 50);
        Integer cap = (limitRows == null || limitRows < 1) ? maxRows : Math.min(limitRows, maxRows);

        String likeTerm = '%' + (term == null ? '' : String.escapeSingleQuotes(term.trim())) + '%';
        String soql = 'SELECT Id, Name, Region__c, Customer_Status__c, Health_Score__c, Phone ' +
                      'FROM Account WHERE Name LIKE :likeTerm';
        if (String.isNotBlank(region)) {
            soql += ' AND Region__c = :region';
        }
        if (String.isNotBlank(status)) {
            soql += ' AND Customer_Status__c = :status';
        }
        soql += ' ORDER BY Name LIMIT ' + cap;
        return Database.query(soql);
    }

    public static CustomerDetail getDetail(Id accountId) {
        SecurityService.requireRead(Account.SObjectType);
        CustomerDetail d = new CustomerDetail();
        List<Account> accts = [SELECT Id, Name, Region__c, Customer_Status__c, Health_Score__c,
                                      Phone, Annual_Revenue_Band__c
                               FROM Account WHERE Id = :accountId LIMIT 1];
        if (accts.isEmpty()) {
            throw new AuraHandledException('Customer not found.');
        }
        d.account = accts[0];
        d.contacts = [SELECT Id, Name, Email, Title FROM Contact
                      WHERE AccountId = :accountId ORDER BY Name LIMIT 100];
        d.opps = [SELECT Id, Name, StageName, Amount, CloseDate FROM Opportunity
                  WHERE AccountId = :accountId ORDER BY CloseDate DESC LIMIT 100];
        d.cases = [SELECT Id, Subject, Status, Priority FROM Case
                   WHERE AccountId = :accountId ORDER BY CreatedDate DESC LIMIT 100];
        d.activities = [SELECT Id, Type__c, Subject__c, Activity_Date__c FROM Activity_Log__c
                        WHERE Account__c = :accountId ORDER BY Activity_Date__c DESC LIMIT 100];
        return d;
    }

    /** Creates or updates an account. Rejects a duplicate Name + Region on create. */
    public static Id saveAccount(Account a) {
        if (a == null || String.isBlank(a.Name)) {
            throw new AuraHandledException('Customer name is required.');
        }
        a.Name = a.Name.trim();
        if (a.Id == null) {
            SecurityService.requireCreate(Account.SObjectType);
            checkDuplicate(a);
            insert a;
            AuditService.log('CREATE_CUSTOMER', 'Account', a.Id, AuditService.OUTCOME_SUCCESS,
                             'Created customer ' + a.Name);
        } else {
            SecurityService.requireUpdate(Account.SObjectType);
            update a;
            AuditService.log('UPDATE_CUSTOMER', 'Account', a.Id, AuditService.OUTCOME_SUCCESS,
                             'Updated customer ' + a.Name);
        }
        return a.Id;
    }

    private static void checkDuplicate(Account a) {
        Integer n = [SELECT COUNT() FROM Account
                     WHERE Name = :a.Name AND Region__c = :a.Region__c];
        if (n > 0) {
            throw new AuraHandledException('A customer named "' + a.Name + '" already exists in this region.');
        }
    }

    /**
     * Health score 0-100. Start at 60; each open case costs 10 (max 40 total);
     * each activity in the last 30 days adds 5 (max 20); each Closed Won opportunity adds 10 (max 20).
     */
    public static Integer computeHealthScore(Id accountId) {
        Integer openCases = [SELECT COUNT() FROM Case
                             WHERE AccountId = :accountId AND IsClosed = false];
        Integer recent = [SELECT COUNT() FROM Activity_Log__c
                          WHERE Account__c = :accountId AND Activity_Date__c = LAST_N_DAYS:30];
        Integer won = [SELECT COUNT() FROM Opportunity
                       WHERE AccountId = :accountId AND StageName = 'Closed Won'];
        Integer score = 60 - Math.min(openCases * 10, 40) + Math.min(recent * 5, 20) + Math.min(won * 10, 20);
        return Math.max(0, Math.min(100, score));
    }
}
