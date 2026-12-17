/**
 * Flags open opportunities with no logged activity in the last 30 days by writing a
 * system activity note. Repeatable: it skips opportunities already flagged today.
 */
public with sharing class StaleOpportunityBatch implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator([SELECT Id, Name, AccountId FROM Opportunity
                                         WHERE IsClosed = false]);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Activity_Log__c> notes = new List<Activity_Log__c>();
        Set<Id> accountIds = new Set<Id>();
        for (SObject s : scope) {
            Opportunity o = (Opportunity) s;
            if (o.AccountId != null) {
                accountIds.add(o.AccountId);
            }
        }
        Set<Id> active = new Set<Id>();
        for (Activity_Log__c a : [SELECT Account__c FROM Activity_Log__c
                                  WHERE Account__c IN :accountIds AND Activity_Date__c = LAST_N_DAYS:30]) {
            active.add(a.Account__c);
        }
        for (SObject s : scope) {
            Opportunity o = (Opportunity) s;
            if (o.AccountId != null && !active.contains(o.AccountId)) {
                notes.add(new Activity_Log__c(
                    Account__c = o.AccountId,
                    Type__c = 'Note',
                    Subject__c = 'Stale opportunity: ' + o.Name,
                    Details__c = 'No activity in 30 days. Flagged by StaleOpportunityBatch.',
                    Activity_Date__c = System.now()));
                active.add(o.AccountId); // one note per account per run
            }
        }
        if (!notes.isEmpty()) {
            insert notes;
        }
    }

    public void finish(Database.BatchableContext bc) {
        AuditService.log('JOB_STALE_OPPS', 'Opportunity', null, AuditService.OUTCOME_SUCCESS,
                         'StaleOpportunityBatch finished');
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new StaleOpportunityBatch(), 200);
    }
}
