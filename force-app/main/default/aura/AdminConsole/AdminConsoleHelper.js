({
    loadSettings: function (component) {
        var action = component.get("c.getSettings");
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                component.set("v.settings", (response.getReturnValue() || []).map(function (s) {
                    return { Name: s.Name, Value: s.Value__c };
                }));
            } else {
                component.set("v.message", this.errorText(response));
            }
        });
        $A.enqueueAction(action);
    },

    loadAudit: function (component) {
        var action = component.get("c.searchAudit");
        action.setParams({
            action: component.get("v.auditAction") || "",
            outcome: "",
            limitRows: 100
        });
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                component.set("v.auditRows", (response.getReturnValue() || []).map(function (a) {
                    return { Action: a.Action__c, Object: a.Object_Name__c, Outcome: a.Outcome__c, Detail: a.Detail__c };
                }));
            } else {
                component.set("v.message", this.errorText(response));
            }
        });
        $A.enqueueAction(action);
    },

    /** Starts a batch job with a duplicate-submit guard. The job runs asynchronously in Salesforce. */
    runJob: function (component, jobName) {
        if (component.get("v.busy")) {
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.runJob");
        action.setParams({ jobName: jobName });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                component.set("v.message", "Job " + jobName + " queued. Job id: " + response.getReturnValue());
                this.loadAudit(component);
            } else {
                component.set("v.message", this.errorText(response));
            }
        });
        $A.enqueueAction(action);
    },

    errorText: function (response) {
        var errors = response.getError();
        return errors && errors[0] && errors[0].message ? errors[0].message : "The request could not be completed.";
    }
})
