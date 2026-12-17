({
    /**
     * Calls a server action with duplicate-submit protection (busy flag) and
     * shows the outcome. Refreshes the quote list after successful changes.
     */
    call: function (component, actionName, params, successText, onSuccess) {
        if (component.get("v.busy")) {
            return;
        }
        component.set("v.busy", true);
        var action = component.get(actionName);
        action.setParams(params);
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                component.set("v.message", successText);
                if (onSuccess) {
                    onSuccess(response.getReturnValue());
                }
                this.refresh(component);
            } else {
                component.set("v.message", this.errorText(response));
            }
        });
        $A.enqueueAction(action);
    },

    refresh: function (component) {
        var action = component.get("c.listQuotes");
        action.setParams({ limitRows: 50 });
        action.setCallback(this, function (response) {
            if (response.getState() !== "SUCCESS") {
                component.set("v.message", this.errorText(response));
                return;
            }
            component.set("v.quotes", (response.getReturnValue() || []).map(function (q) {
                return { Name: q.Name, Status: q.Status__c, Discount: q.Discount_Pct__c, Total: q.Total__c, "ValidUntil": q.Valid_Until__c };
            }));
        });
        $A.enqueueAction(action);
    },

    errorText: function (response) {
        var errors = response.getError();
        return errors && errors[0] && errors[0].message ? errors[0].message : "The request could not be completed.";
    }
})
