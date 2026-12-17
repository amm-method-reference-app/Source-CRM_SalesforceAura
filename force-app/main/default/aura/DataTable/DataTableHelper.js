({
    /**
     * Renders header and rows as plain DOM nodes. Text is set with textContent, so server
     * data is never injected as HTML. Columns come from the comma-separated `columns` attribute;
     * each row key is the column label with spaces removed (e.g. "Region" -> row.Region).
     */
    renderRows: function (component) {
        var head = component.find("head");
        var body = component.find("body");
        var empty = component.find("empty");
        var table = component.find("table");
        if (!head || !body) {
            return;
        }
        var headEl = head.getElement();
        var bodyEl = body.getElement();
        if (!headEl || !bodyEl) {
            return;
        }
        var cols = (component.get("v.columns") || "").split(",").map(function (c) { return c.trim(); }).filter(Boolean);
        var rows = component.get("v.rows") || [];
        var linkField = component.get("v.linkField");
        var linkView = component.get("v.linkView");

        headEl.textContent = "";
        var htr = document.createElement("tr");
        cols.forEach(function (col) {
            var th = document.createElement("th");
            th.setAttribute("scope", "col");
            th.textContent = col;
            htr.appendChild(th);
        });
        headEl.appendChild(htr);

        bodyEl.textContent = "";
        var self = this;
        rows.forEach(function (row) {
            var tr = document.createElement("tr");
            cols.forEach(function (col) {
                var td = document.createElement("td");
                var key = col.replace(/\s+/g, "");
                td.textContent = row[key] === null || row[key] === undefined ? "" : String(row[key]);
                tr.appendChild(td);
            });
            if (linkView) {
                var id = row[linkField];
                tr.className = "crm-row-link";
                tr.setAttribute("tabindex", "0");
                tr.onclick = function () { self.fireNavigate(linkView, id); };
                tr.onkeydown = function (e) {
                    if (e.key === "Enter") {
                        self.fireNavigate(linkView, id);
                    }
                };
            }
            bodyEl.appendChild(tr);
        });

        if (empty) {
            $A.util.toggleClass(empty, "crm-hidden", rows.length > 0);
        }
        if (table) {
            $A.util.toggleClass(table, "crm-hidden", rows.length === 0);
        }
    },

    fireNavigate: function (view, recordId) {
        $A.get("e.c:Navigate").setParams({ target: view, recordId: recordId }).fire();
    }
})
