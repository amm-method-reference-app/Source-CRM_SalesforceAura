/**
 * Reporting: top accounts and pipeline CSV with RFC 4180 escaping.
 */
public with sharing class ReportService {

    public static String csvEscape(String s) {
        if (s == null) {
            return '';
        }
        Boolean needsQuotes = s.contains(',') || s.contains('"') || s.contains('\n') || s.contains('\r');
        String body = s.replace('"', '""');
        return needsQuotes ? '"' + body + '"' : body;
    }

    public static List<Account> topAccounts(Integer n) {
        SecurityService.requireRead(Account.SObjectType);
        Integer cap = (n == null || n < 1) ? 10 : Math.min(n, 100);
        return [SELECT Id, Name, Region__c, Health_Score__c FROM Account
                ORDER BY Health_Score__c DESC NULLS LAST, Name LIMIT :cap];
    }

    public static String pipelineCsv(Date fromDate, Date toDate) {
        SecurityService.requireRead(Opportunity.SObjectType);
        if (fromDate == null || toDate == null || fromDate > toDate) {
            throw new AuraHandledException('Choose a valid date range.');
        }
        List<String> lines = new List<String>();
        lines.add('Opportunity,Account,Stage,Amount,CloseDate');
        for (Opportunity o : [SELECT Name, Account.Name, StageName, Amount, CloseDate
                              FROM Opportunity
                              WHERE CloseDate >= :fromDate AND CloseDate <= :toDate
                              ORDER BY CloseDate, Name LIMIT 5000]) {
            String accountName = o.AccountId == null ? '' : o.Account.Name;
            lines.add(csvEscape(o.Name) + ',' + csvEscape(accountName) + ',' +
                      csvEscape(o.StageName) + ',' + (o.Amount == null ? '' : String.valueOf(o.Amount)) + ',' +
                      String.valueOf(o.CloseDate));
        }
        return String.join(lines, '\n');
    }
}
