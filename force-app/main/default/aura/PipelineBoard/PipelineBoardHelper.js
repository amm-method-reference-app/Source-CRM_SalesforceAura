({
    refresh: function (component) {
        var action = component.get("c.pipelineSummary");
        action.setCallback(this, function (response) {
            if (response.getState() !== "SUCCESS") {
                component.set("v.message", this.errorText(response));
                return;
            }
            component.set("v.stages", (response.getReturnValue() || []).map(function (s) {
                return { Stage: s.stage, Count: s.count, Amount: s.amount };
            }));
        });
        $A.enqueueAction(action);
    },

    errorText: function (response) {
        var errors = response.getError();
        return errors && errors[0] && errors[0].message ? errors[0].message : "The request could not be completed.";
    }
})
