({
    runSearch: function (component) {
        if (component.get("v.busy")) {
            return;
        }
        component.set("v.busy", true);
        var action = component.get("c.search");
        action.setParams({
            term: component.get("v.term") || "",
            region: component.get("v.region") || "",
            status: component.get("v.status") || "",
            limitRows: 50
        });
        action.setCallback(this, function (response) {
            component.set("v.busy", false);
            if (response.getState() !== "SUCCESS") {
                this.note(component, this.errorText(response), "error");
                return;
            }
            var accounts = response.getReturnValue() || [];
            component.set("v.rows", accounts.map(function (a) {
                return { Id: a.Id, Name: a.Name, Region: a.Region__c, Status: a.Customer_Status__c, Health: a.Health_Score__c };
            }));
            component.set("v.message", accounts.length ? accounts.length + " customer(s) found." : "No customers match these filters.");
        });
        $A.enqueueAction(action);
    },

    note: function (component, text, type) {
        $A.get("e.c:Notify").setParams({ text: text, type: type }).fire();
    },

    errorText: function (response) {
        var errors = response.getError();
        return errors && errors[0] && errors[0].message ? errors[0].message : "The request could not be completed.";
    }
})
