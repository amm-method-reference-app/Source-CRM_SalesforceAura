({
    doInit: function (component, event, helper) {
        helper.loadUser(component);
    },

    go: function (component, event, helper) {
        var target = event.currentTarget.getAttribute("data-view");
        component.set("v.view", target);
        component.set("v.recordId", null);
        component.set("v.notice", "");
    },

    onNavigate: function (component, event) {
        component.set("v.view", event.getParam("target"));
        component.set("v.recordId", event.getParam("recordId") || null);
    },

    onNotify: function (component, event) {
        component.set("v.noticeType", event.getParam("type") || "info");
        component.set("v.notice", event.getParam("text") || "");
    }
})
