/**
 * Central authorization boundary. Every @AuraEnabled entry point calls these checks
 * before touching data. Client-side hiding of buttons is never relied upon.
 * Synthetic demo application; not production security.
 */
public with sharing class SecurityService {

    public class AccessException extends Exception {}

    /** True when the running user holds the CRM_Manager permission set. */
    public static Boolean isManager() {
        Integer n = [SELECT COUNT() FROM PermissionSetAssignment
                     WHERE AssigneeId = :UserInfo.getUserId()
                     AND PermissionSet.Name = 'CRM_Manager'];
        return n > 0;
    }

    public static void requireRead(Schema.SObjectType t) {
        if (!t.getDescribe().isAccessible()) {
            throw new AccessException('You do not have read access to ' + t.getDescribe().getLabel() + '.');
        }
    }

    public static void requireCreate(Schema.SObjectType t) {
        if (!t.getDescribe().isCreateable()) {
            throw new AccessException('You do not have permission to create ' + t.getDescribe().getLabel() + '.');
        }
    }

    public static void requireUpdate(Schema.SObjectType t) {
        if (!t.getDescribe().isUpdateable()) {
            throw new AccessException('You do not have permission to edit ' + t.getDescribe().getLabel() + '.');
        }
    }

    public static void requireManager() {
        if (!isManager()) {
            throw new AccessException('This action requires the CRM Manager role.');
        }
    }
}
