({
    doInit: function (component, event, helper) {
        helper.loadSettings(component);
        helper.loadAudit(component);
    },

    saveSetting: function (component, event, helper) {
        if (component.get("v.busy")) {
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.saveSetting");
        action.setParams({
            key: component.get("v.settingKey"),
            value: component.get("v.settingValue")
        });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                component.set("v.message", "Setting saved.");
                helper.loadSettings(component);
            } else {
                component.set("v.message", helper.errorText(response));
            }
        });
        $A.enqueueAction(action);
    },

    runStale: function (component, event, helper) {
        helper.runJob(component, "STALE_OPPS");
    },

    runExpiry: function (component, event, helper) {
        helper.runJob(component, "QUOTE_EXPIRY");
    },

    searchAudit: function (component, event, helper) {
        helper.loadAudit(component);
    }
})
