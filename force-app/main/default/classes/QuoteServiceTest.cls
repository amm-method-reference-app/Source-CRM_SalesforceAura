/**
 * Unit tests for quote rules, CSV escaping and the batch. Uses only synthetic data
 * created inside the test transaction.
 */
@isTest
private class QuoteServiceTest {

    static Opportunity makeOpp() {
        Account a = new Account(Name = 'TEST Acme Synthetic', Region__c = 'North');
        insert a;
        Opportunity o = new Opportunity(Name = 'TEST Opp', AccountId = a.Id, StageName = 'Prospecting',
                                        CloseDate = Date.today().addDays(60), Amount = 1000);
        insert o;
        return o;
    }

    static Product_Catalog__c makeProduct(Decimal price, Boolean active) {
        Product_Catalog__c p = new Product_Catalog__c(Name = 'TEST Product', SKU__c = 'SKU-' + String.valueOf(DateTime.now().getTime()) + '-' + String.valueOf(Math.mod(Math.abs(Crypto.getRandomInteger()), 100000)),
                                                      List_Price__c = price, Active__c = active, Family__c = 'Software');
        insert p;
        return p;
    }

    static testMethod void totalsRecalculateFromLines() {
        Opportunity o = makeOpp();
        Id qid = QuoteService.createQuote(o.Id);
        Product_Catalog__c p = makeProduct(100, true);
        QuoteService.addLine(qid, p.Id, 3);
        Quote__c q = [SELECT Subtotal__c, Total__c FROM Quote__c WHERE Id = :qid];
        System.assertEquals(300.00, q.Subtotal__c);
        System.assertEquals(300.00, q.Total__c);
    }

    static testMethod void discountOverThresholdNeedsApproval() {
        Opportunity o = makeOpp();
        Id qid = QuoteService.createQuote(o.Id);
        QuoteService.addLine(qid, makeProduct(200, true).Id, 1);
        QuoteService.applyDiscount(qid, 20);
        Quote__c q = [SELECT Status__c, Total__c FROM Quote__c WHERE Id = :qid];
        System.assertEquals(QuoteService.PENDING, q.Status__c);
        System.assertEquals(160.00, q.Total__c);
    }

    static testMethod void rejectsZeroQuantityAndInactiveProduct() {
        Opportunity o = makeOpp();
        Id qid = QuoteService.createQuote(o.Id);
        Boolean failedQty = false;
        try {
            QuoteService.addLine(qid, makeProduct(10, true).Id, 0);
        } catch (AuraHandledException ex) {
            failedQty = true;
        }
        System.assert(failedQty, 'Zero quantity must be rejected');
        Boolean failedInactive = false;
        try {
            QuoteService.addLine(qid, makeProduct(10, false).Id, 1);
        } catch (AuraHandledException ex) {
            failedInactive = true;
        }
        System.assert(failedInactive, 'Inactive product must be rejected');
    }

    static testMethod void expiryBatchExpiresPastDueQuotes() {
        Opportunity o = makeOpp();
        Id qid = QuoteService.createQuote(o.Id);
        Quote__c q = new Quote__c(Id = qid, Valid_Until__c = Date.today().addDays(-1));
        update q;
        Test.startTest();
        Database.executeBatch(new QuoteExpiryBatch(), 200);
        Test.stopTest();
        Quote__c after = [SELECT Status__c FROM Quote__c WHERE Id = :qid];
        System.assertEquals('Expired', after.Status__c);
    }

    static testMethod void csvEscapingHandlesSpecialCharacters() {
        System.assertEquals('"a,b"', ReportService.csvEscape('a,b'));
        System.assertEquals('"say ""hi"""', ReportService.csvEscape('say "hi"'));
        System.assertEquals('', ReportService.csvEscape(null));
        System.assertEquals('plain', ReportService.csvEscape('plain'));
    }

    static testMethod void staleBatchFlagsOpenOpportunityWithoutActivity() {
        Opportunity o = makeOpp();
        Test.startTest();
        Database.executeBatch(new StaleOpportunityBatch(), 200);
        Test.stopTest();
        Integer notes = [SELECT COUNT() FROM Activity_Log__c WHERE Account__c = :o.AccountId];
        System.assertEquals(1, notes);
    }
}
