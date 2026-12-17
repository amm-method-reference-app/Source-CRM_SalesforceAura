/**
 * Thin Aura controller for quoting and approvals. Rules are in QuoteService.
 */
public with sharing class QuoteController {

    @AuraEnabled
    public static Id createQuote(Id oppId) {
        try {
            return QuoteService.createQuote(oppId);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static void addLine(Id quoteId, Id productId, Integer qty) {
        try {
            QuoteService.addLine(quoteId, productId, qty);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static void applyDiscount(Id quoteId, Decimal pct) {
        try {
            QuoteService.applyDiscount(quoteId, pct);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static void decide(Id quoteId, Boolean approve, String comments) {
        try {
            QuoteService.decide(quoteId, approve, comments);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static void accept(Id quoteId) {
        try {
            QuoteService.accept(quoteId);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static List<Quote__c> listQuotes(Integer limitRows) {
        SecurityService.requireRead(Quote__c.SObjectType);
        Integer cap = (limitRows == null || limitRows < 1) ? 50 : Math.min(limitRows, 200);
        return [SELECT Id, Name, Status__c, Total__c, Discount_Pct__c, Valid_Until__c, Opportunity__c
                FROM Quote__c ORDER BY CreatedDate DESC LIMIT :cap];
    }
}
