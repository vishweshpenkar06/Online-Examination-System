(function () {
    "use strict";

    var pool = document.querySelector("[data-question-pool]");
    if (!pool) return;

    var search = document.querySelector("[data-pool-search]");
    var count = document.querySelector("[data-pool-count]");
    var total = document.querySelector("[data-pool-total]");

    function items() {
        return Array.prototype.slice.call(pool.querySelectorAll("[data-pool-item]"));
    }

    function updateSummary() {
        var selected = items().filter(function (item) {
            var checkbox = item.querySelector('input[name="questionIds"]');
            return checkbox && checkbox.checked;
        });
        var marks = selected.reduce(function (sum, item) {
            return sum + (parseInt(item.getAttribute("data-marks") || "1", 10) || 0);
        }, 0);
        if (count) count.textContent = selected.length + " selected";
        if (total) total.textContent = marks + " marks";
    }

    function filterPool() {
        var query = search ? search.value.trim().toLowerCase() : "";
        items().forEach(function (item) {
            var text = (item.getAttribute("data-pool-text") || "").toLowerCase();
            item.hidden = query !== "" && text.indexOf(query) === -1;
        });
    }

    if (search) {
        search.addEventListener("input", filterPool);
    }
    pool.addEventListener("change", updateSummary);

    var selectAll = document.querySelector("[data-pool-select-all]");
    if (selectAll) {
        selectAll.addEventListener("click", function () {
            items().forEach(function (item) {
                if (!item.hidden) {
                    var checkbox = item.querySelector('input[name="questionIds"]');
                    if (checkbox) checkbox.checked = true;
                }
            });
            updateSummary();
        });
    }
    var clearAll = document.querySelector("[data-pool-clear]");
    if (clearAll) {
        clearAll.addEventListener("click", function () {
            items().forEach(function (item) {
                var checkbox = item.querySelector('input[name="questionIds"]');
                if (checkbox) checkbox.checked = false;
            });
            updateSummary();
        });
    }

    pool.addEventListener("click", function (event) {
        var button = event.target.closest("[data-pool-move]");
        if (!button) return;
        var item = button.closest("[data-pool-item]");
        var direction = button.getAttribute("data-pool-move");
        if (direction === "up" && item.previousElementSibling) {
            pool.insertBefore(item, item.previousElementSibling);
        }
        if (direction === "down" && item.nextElementSibling) {
            pool.insertBefore(item.nextElementSibling, item);
        }
    });

    updateSummary();
})();
