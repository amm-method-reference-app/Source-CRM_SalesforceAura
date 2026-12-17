/**
 * Marks Draft or Approved quotes past their Valid_Until__c date as Expired.
 * Repeatable: quotes already Expired, Accepted or Rejected are not selected.
 */
public with sharing class QuoteExpiryBatch implements Database.Batchable<SObject> {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Status__c FROM Quote__c
                                         WHERE Valid_Until__c < TODAY
                                         AND Status__c IN ('Draft', 'Approved')]);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Quote__c> toExpire = new List<Quote__c>();
        for (SObject s : scope) {
            Quote__c q = (Quote__c) s;
            q.Status__c = 'Expired';
            toExpire.add(q);
        }
        if (!toExpire.isEmpty()) {
            update toExpire;
        }
    }

    public void finish(Database.BatchableContext bc) {
        AuditService.log('JOB_QUOTE_EXPIRY', 'Quote__c', null, AuditService.OUTCOME_SUCCESS,
                         'QuoteExpiryBatch finished');
    }
}
