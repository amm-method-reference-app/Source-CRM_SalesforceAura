({
    loadTop: function (component) {
        var action = component.get("c.topAccounts");
        action.setParams({ n: 10 });
        action.setCallback(this, function (response) {
            if (response.getState() !== "SUCCESS") {
                var errors = response.getError();
                component.set("v.message", errors && errors[0] ? errors[0].message : "The request could not be completed.");
                return;
            }
            component.set("v.topRows", (response.getReturnValue() || []).map(function (a) {
                return { Name: a.Name, Region: a.Region__c, Health: a.Health_Score__c };
            }));
        });
        $A.enqueueAction(action);
    }
})
