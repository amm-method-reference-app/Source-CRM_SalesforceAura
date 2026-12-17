({
    loadUser: function (component) {
        // Role check and name come from the server; the UI only hides menus.
        var action = component.get("c.systemInfo");
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                var info = response.getReturnValue() || {};
                component.set("v.userName", info["User"] || "");
                component.set("v.isManager", info["Manager"] === "true");
            }
        });
        $A.enqueueAction(action);
    }
})
