({
    doInit: function (component, event, helper) {
        var pipe = component.get("c.pipeline");
        pipe.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                component.set("v.stages", (response.getReturnValue() || []).map(function (s) {
                    return { Stage: s.stage, Count: s.count, Amount: s.amount };
                }));
            } else {
                var errors = response.getError();
                component.set("v.message", errors && errors[0] ? errors[0].message : "The request could not be completed.");
            }
        });
        var quotes = component.get("c.recentQuotes");
        quotes.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                component.set("v.quotes", (response.getReturnValue() || []).map(function (q) {
                    return { Name: q.Name, Status: q.Status__c, Total: q.Total__c };
                }));
            }
        });
        $A.enqueueAction(pipe);
        $A.enqueueAction(quotes);
    }
})
