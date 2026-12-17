/**
 * Keeps quote totals consistent with their lines. All rules are in QuoteService.recalculate.
 */
trigger QuoteLineTrigger on Quote_Line__c (after insert, after update, after delete) {
    Set<Id> quoteIds = new Set<Id>();
    if (Trigger.isDelete) {
        for (Quote_Line__c l : Trigger.old) {
            quoteIds.add(l.Quote__c);
        }
    } else {
        for (Quote_Line__c l : Trigger.new) {
            quoteIds.add(l.Quote__c);
        }
    }
    for (Id qid : quoteIds) {
        QuoteService.recalculate(qid);
    }
}
