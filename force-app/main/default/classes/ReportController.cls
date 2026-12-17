/**
 * Thin Aura controller for the reports screen. Logic is in ReportService.
 */
public with sharing class ReportController {

    @AuraEnabled
    public static List<Account> topAccounts(Integer n) {
        try {
            return ReportService.topAccounts(n);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static String pipelineCsv(Date fromDate, Date toDate) {
        try {
            return ReportService.pipelineCsv(fromDate, toDate);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }
}
