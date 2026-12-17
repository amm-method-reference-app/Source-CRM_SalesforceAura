/**
 * Reads externalized numeric settings from the App_Setting__c list custom object.
 * Missing or malformed values fall back to the supplied default.
 */
public with sharing class SettingsService {

    public static Decimal getDecimal(String key, Decimal fallback) {
        List<App_Setting__c> rows = [SELECT Value__c FROM App_Setting__c
                                     WHERE Name = :key LIMIT 1];
        if (rows.isEmpty() || rows[0].Value__c == null) {
            return fallback;
        }
        try {
            return Decimal.valueOf(rows[0].Value__c.trim());
        } catch (Exception ex) {
            return fallback;
        }
    }

    public static Integer getInteger(String key, Integer fallback) {
        Decimal d = getDecimal(key, fallback);
        return d == null ? fallback : d.intValue();
    }
}
