({
    approve: function (component, event, helper) {
        helper.decide(component, true);
    },

    reject: function (component, event, helper) {
        helper.decide(component, false);
    }
})
