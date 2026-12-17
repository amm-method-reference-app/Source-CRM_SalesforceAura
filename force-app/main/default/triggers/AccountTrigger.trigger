/**
 * Normalizes account names and defaults the customer status.
 */
trigger AccountTrigger on Account (before insert, before update) {
    for (Account a : Trigger.new) {
        if (a.Name != null) {
            a.Name = a.Name.trim();
        }
        if (Trigger.isInsert && a.Customer_Status__c == null) {
            a.Customer_Status__c = 'Prospect';
        }
    }
}
