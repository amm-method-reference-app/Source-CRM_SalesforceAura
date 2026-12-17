/**
 * Dashboard data: pipeline by stage and recent quotes. Read-only.
 */
public with sharing class DashboardController {

    @AuraEnabled
    public static List<OpportunityService.StageSummary> pipeline() {
        try {
            return OpportunityService.pipelineSummary();
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static List<Quote__c> recentQuotes() {
        try {
            return QuoteController.listQuotes(5);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }
}
