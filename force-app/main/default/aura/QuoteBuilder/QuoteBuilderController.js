({
    doInit: function (component, event, helper) {
        helper.refresh(component);
    },

    create: function (component, event, helper) {
        helper.call(component, "c.createQuote", { oppId: component.get("v.oppId") },
            "Quote created.", function (id) { component.set("v.quoteId", id); });
    },

    addLine: function (component, event, helper) {
        var qty = parseInt(component.get("v.qty"), 10);
        helper.call(component, "c.addLine", {
            quoteId: component.get("v.quoteId"),
            productId: component.get("v.productId"),
            qty: qty
        }, "Line added.");
    },

    discount: function (component, event, helper) {
        var pct = parseFloat(component.get("v.discount"));
        helper.call(component, "c.applyDiscount", {
            quoteId: component.get("v.quoteId"),
            pct: pct
        }, "Discount applied.");
    },

    accept: function (component, event, helper) {
        helper.call(component, "c.accept", { quoteId: component.get("v.quoteId") }, "Quote accepted.");
    }
})
