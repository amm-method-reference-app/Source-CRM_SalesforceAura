({
    load: function (component) {
        var id = component.get("v.recordId");
        if (!id) {
            return;
        }
        var action = component.get("c.getDetail");
        action.setParams({ accountId: id });
        action.setCallback(this, function (response) {
            if (response.getState() !== "SUCCESS") {
                component.set("v.message", this.errorText(response));
                return;
            }
            var d = response.getReturnValue();
            // Flatten to the shapes DataTable expects.
            d.contacts = (d.contacts || []).map(function (c) { return { Name: c.Name, Email: c.Email, Title: c.Title }; });
            d.opps = (d.opps || []).map(function (o) { return { Name: o.Name, Stage: o.StageName, Amount: o.Amount, CloseDate: o.CloseDate }; });
            d.cases = (d.cases || []).map(function (c) { return { Subject: c.Subject, Status: c.Status, Priority: c.Priority }; });
            d.activities = (d.activities || []).map(function (a) { return { Type: a.Type__c, Subject: a.Subject__c, Date: a.Activity_Date__c }; });
            component.set("v.detail", d);
        });
        $A.enqueueAction(action);
    },

    errorText: function (response) {
        var errors = response.getError();
        return errors && errors[0] && errors[0].message ? errors[0].message : "The request could not be completed.";
    }
})
