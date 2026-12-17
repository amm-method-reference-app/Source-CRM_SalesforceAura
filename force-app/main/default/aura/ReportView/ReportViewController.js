({
    doInit: function (component, event, helper) {
        helper.loadTop(component);
    },

    buildCsv: function (component, event, helper) {
        if (component.get("v.busy")) {
            return;
        }
        var from = component.get("v.fromDate");
        var to = component.get("v.toDate");
        if (!from || !to) {
            component.set("v.message", "Choose both dates.");
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.pipelineCsv");
        action.setParams({ fromDate: from, toDate: to });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                component.set("v.csv", response.getReturnValue() || "");
                component.set("v.message", "CSV built at " + new Date().toISOString() + " (UTC).");
            } else {
                var errors = response.getError();
                component.set("v.message", errors && errors[0] ? errors[0].message : "The request could not be completed.");
            }
        });
        $A.enqueueAction(action);
    }
})
