({
    doInit: function (component, event, helper) {
        helper.load(component);
    },

    recalc: function (component, event, helper) {
        if (component.get("v.busy")) {
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.recalculateHealth");
        action.setParams({ accountId: component.get("v.recordId") });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                component.set("v.message", "Health score is now " + response.getReturnValue() + ".");
                helper.load(component);
            } else {
                component.set("v.message", helper.errorText(response));
            }
        });
        $A.enqueueAction(action);
    }
})
