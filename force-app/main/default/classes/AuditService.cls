/**
 * Writes one Audit_Entry__c per protected action. Never records passwords or
 * other secrets; callers pass only business identifiers in the detail text.
 */
public with sharing class AuditService {

    public static final String OUTCOME_SUCCESS = 'Success';
    public static final String OUTCOME_DENIED = 'Denied';
    public static final String OUTCOME_ERROR = 'Error';

    public static void log(String action, String objectName, Id recordId,
                           String outcome, String detail) {
        Audit_Entry__c e = new Audit_Entry__c(
            Action__c = truncate(action, 60),
            Object_Name__c = truncate(objectName, 60),
            Record_Id__c = recordId == null ? null : String.valueOf(recordId),
            Outcome__c = outcome,
            Detail__c = truncate(detail, 1000),
            Actor__c = UserInfo.getUserId()
        );
        insert e;
    }

    private static String truncate(String s, Integer maxLen) {
        if (s == null) {
            return null;
        }
        return s.length() > maxLen ? s.substring(0, maxLen) : s;
    }
}
