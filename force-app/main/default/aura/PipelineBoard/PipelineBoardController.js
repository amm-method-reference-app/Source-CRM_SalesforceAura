({
    doInit: function (component, event, helper) {
        helper.refresh(component);
    },

    advance: function (component, event, helper) {
        if (component.get("v.busy")) {
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.advanceStage");
        action.setParams({
            oppId: component.get("v.oppId"),
            newStage: component.get("v.newStage")
        });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                component.set("v.message", "Stage updated.");
                helper.refresh(component);
            } else {
                component.set("v.message", helper.errorText(response));
            }
        });
        $A.enqueueAction(action);
    }
})
