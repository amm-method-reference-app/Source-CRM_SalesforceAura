/**
 * Administration: audit search, settings, system info and manual job runs.
 * Every method requires the CRM Manager permission set.
 */
public with sharing class AdminController {

    @AuraEnabled
    public static List<Audit_Entry__c> searchAudit(String action, String outcome, Integer limitRows) {
        try {
            SecurityService.requireManager();
            SecurityService.requireRead(Audit_Entry__c.SObjectType);
            Integer cap = (limitRows == null || limitRows < 1) ? 100 : Math.min(limitRows, 500);
            String actionLike = '%' + (action == null ? '' : action.trim()) + '%';
            String soql = 'SELECT Id, Name, Action__c, Object_Name__c, Record_Id__c, Outcome__c, Detail__c, CreatedDate, Actor__r.Name ' +
                          'FROM Audit_Entry__c WHERE Id != null';
            if (String.isNotBlank(action)) {
                soql += ' AND Action__c LIKE :actionLike';
            }
            if (String.isNotBlank(outcome)) {
                soql += ' AND Outcome__c = :outcome';
            }
            soql += ' ORDER BY CreatedDate DESC LIMIT ' + cap;
            return Database.query(soql);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static List<App_Setting__c> getSettings() {
        try {
            SecurityService.requireManager();
            return [SELECT Id, Name, Value__c FROM App_Setting__c ORDER BY Name LIMIT 100];
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static void saveSetting(String key, String value) {
        try {
            SecurityService.requireManager();
            SecurityService.requireUpdate(App_Setting__c.SObjectType);
            if (String.isBlank(key) || key.length() > 80) {
                throw new AuraHandledException('Setting name is required (max 80 characters).');
            }
            if (value == null || value.length() > 255) {
                throw new AuraHandledException('Value is required (max 255 characters).');
            }
            List<App_Setting__c> rows = [SELECT Id FROM App_Setting__c WHERE Name = :key LIMIT 1];
            if (rows.isEmpty()) {
                insert new App_Setting__c(Name = key, Value__c = value);
            } else {
                update new App_Setting__c(Id = rows[0].Id, Value__c = value);
            }
            AuditService.log('SAVE_SETTING', 'App_Setting__c', null, AuditService.OUTCOME_SUCCESS,
                             'Setting ' + key + ' updated');
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static String runJob(String jobName) {
        try {
            SecurityService.requireManager();
            if (jobName == 'STALE_OPPS') {
                return String.valueOf(Database.executeBatch(new StaleOpportunityBatch(), 200));
            }
            if (jobName == 'QUOTE_EXPIRY') {
                return String.valueOf(Database.executeBatch(new QuoteExpiryBatch(), 200));
            }
            throw new AuraHandledException('Unknown job: ' + jobName);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    @AuraEnabled
    public static Map<String, String> systemInfo() {
        Map<String, String> info = new Map<String, String>();
        info.put('User', UserInfo.getName());
        info.put('Organization', UserInfo.getOrganizationName());
        info.put('API', 'Apex / Aura, sourceApiVersion 34.0');
        info.put('Manager', String.valueOf(SecurityService.isManager()));
        return info;
    }
}
