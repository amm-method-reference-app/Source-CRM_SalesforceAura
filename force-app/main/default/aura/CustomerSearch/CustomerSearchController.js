({
    search: function (component, event, helper) {
        helper.runSearch(component);
    },

    create: function (component, event, helper) {
        if (component.get("v.busy")) {
            return;
        }
        var name = component.get("v.newName");
        if (!name || !name.trim()) {
            helper.note(component, "Customer name is required.", "error");
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.saveAccount");
        action.setParams({
            account: { Name: name.trim(), Region__c: component.get("v.newRegion") }
        });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                helper.note(component, "Customer saved.", "success");
                component.set("v.newName", "");
                helper.runSearch(component);
            } else {
                helper.note(component, helper.errorText(response), "error");
            }
        });
        $A.enqueueAction(action);
    }
})
