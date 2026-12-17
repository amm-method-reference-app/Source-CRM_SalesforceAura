({
    decide: function (component, approve) {
        if (component.get("v.busy")) {
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.decide");
        action.setParams({
            quoteId: component.get("v.quoteId"),
            approve: approve,
            comments: component.get("v.comments")
        });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() === "SUCCESS") {
                component.set("v.message", approve ? "Quote approved." : "Quote rejected.");
            } else {
                var errors = response.getError();
                component.set("v.message", errors && errors[0] ? errors[0].message : "The request could not be completed.");
            }
        });
        $A.enqueueAction(action);
    }
})
