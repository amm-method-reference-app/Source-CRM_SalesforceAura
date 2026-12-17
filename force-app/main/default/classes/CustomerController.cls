/**
 * Thin Aura controller for customer screens. Business rules live in CustomerService.
 * Errors are returned as AuraHandledException with safe messages.
 */
public with sharing class CustomerController {

    @AuraEnabled
    public static List<Account> search(String term, String region, String status, Integer limitRows) {
        try {
            return CustomerService.search(term, region, status, limitRows);
        } catch (Exception ex) {
            throw toAura(ex);
        }
    }

    @AuraEnabled
    public static CustomerService.CustomerDetail getDetail(Id accountId) {
        try {
            return CustomerService.getDetail(accountId);
        } catch (Exception ex) {
            throw toAura(ex);
        }
    }

    @AuraEnabled
    public static Id saveAccount(Account account) {
        try {
            return CustomerService.saveAccount(account);
        } catch (Exception ex) {
            throw toAura(ex);
        }
    }

    @AuraEnabled
    public static Integer recalculateHealth(Id accountId) {
        try {
            SecurityService.requireUpdate(Account.SObjectType);
            Integer score = CustomerService.computeHealthScore(accountId);
            update new Account(Id = accountId, Health_Score__c = score);
            AuditService.log('RECALC_HEALTH', 'Account', accountId, AuditService.OUTCOME_SUCCESS,
                             'Health score set to ' + score);
            return score;
        } catch (Exception ex) {
            throw toAura(ex);
        }
    }

    public static AuraHandledException toAura(Exception ex) {
        if (ex instanceof AuraHandledException) {
            return (AuraHandledException) ex;
        }
        AuditService.log('ERROR', 'Account', null, AuditService.OUTCOME_ERROR, ex.getTypeName());
        AuraHandledException out = new AuraHandledException('The request could not be completed. Please try again.');
        return out;
    }
}
