(function () {
    "use strict";

    var root = document.documentElement;
    var themeKey = "exam-theme";

    function setTheme(theme) {
        root.setAttribute("data-theme", theme);
        try {
            window.localStorage.setItem(themeKey, theme);
        } catch (error) {
            /* Storage can be unavailable in private modes. */
        }
        updateThemeControls();
    }

    function updateThemeControls() {
        var isDark = root.getAttribute("data-theme") === "dark";
        document.querySelectorAll("[data-theme-toggle]").forEach(function (button) {
            button.setAttribute("aria-pressed", String(isDark));
            button.setAttribute("aria-label", isDark ? "Switch to light theme" : "Switch to dark theme");
        });
        var meta = document.querySelector('meta[name="theme-color"]');
        if (meta) {
            meta.setAttribute("content", isDark ? "#0c111b" : "#f7f4ee");
        }
    }

    function initTheme() {
        updateThemeControls();
        document.querySelectorAll("[data-theme-toggle]").forEach(function (button) {
            button.addEventListener("click", function () {
                setTheme(root.getAttribute("data-theme") === "dark" ? "light" : "dark");
            });
        });
    }

    function initMobileNavLabel() {
        var toggle = document.querySelector(".nav-toggle");
        var nav = document.getElementById("mainNav");
        if (!toggle || !nav) {
            return;
        }
        nav.addEventListener("shown.bs.collapse", function () {
            toggle.setAttribute("aria-label", "Close navigation");
        });
        nav.addEventListener("hidden.bs.collapse", function () {
            toggle.setAttribute("aria-label", "Open navigation");
        });
    }

    function initConfirmDialogs() {
        var dialog = document.getElementById("confirm-dialog");
        var forms = document.querySelectorAll("form[data-confirm]");
        if (!forms.length) {
            return;
        }

        var pendingForm = null;
        var title = dialog ? dialog.querySelector("#confirm-title") : null;
        var message = dialog ? dialog.querySelector("#confirm-message") : null;
        var confirmButton = dialog ? dialog.querySelector("[data-dialog-confirm]") : null;
        var cancelButton = dialog ? dialog.querySelector("[data-dialog-cancel]") : null;

        forms.forEach(function (form) {
            form.addEventListener("submit", function (event) {
                if (form.dataset.confirmed === "true") {
                    delete form.dataset.confirmed;
                    return;
                }

                if (!dialog || typeof dialog.showModal !== "function") {
                    if (!window.confirm(form.dataset.confirm || "Are you sure?")) {
                        event.preventDefault();
                    }
                    return;
                }

                event.preventDefault();
                pendingForm = form;
                title.textContent = form.dataset.confirmTitle || "Are you sure?";
                message.textContent = form.dataset.confirm || "This action cannot be undone.";
                confirmButton.textContent = form.dataset.confirmButton || "Delete";
                dialog.showModal();
            });
        });

        if (!dialog) {
            return;
        }

        function closeDialog() {
            pendingForm = null;
            dialog.close();
        }

        if (cancelButton) {
            cancelButton.addEventListener("click", closeDialog);
        }

        if (confirmButton) {
            confirmButton.addEventListener("click", function () {
                if (!pendingForm) {
                    closeDialog();
                    return;
                }
                var form = pendingForm;
                pendingForm = null;
                form.dataset.confirmed = "true";
                dialog.close();
                form.requestSubmit();
            });
        }

        dialog.addEventListener("close", function () {
            pendingForm = null;
        });

        dialog.addEventListener("click", function (event) {
            if (event.target === dialog) {
                closeDialog();
            }
        });
    }

    function initPasswordToggles() {
        document.querySelectorAll("[data-password-toggle]").forEach(function (button) {
            var input = document.getElementById(button.getAttribute("data-password-toggle"));
            if (!input) {
                return;
            }
            button.addEventListener("click", function () {
                var show = input.type === "password";
                input.type = show ? "text" : "password";
                button.setAttribute("aria-pressed", String(show));
                button.setAttribute("aria-label", show ? "Hide password" : "Show password");
                var use = button.querySelector("use");
                if (use) {
                    use.setAttribute("href", show ? "#i-eye-off" : "#i-eye");
                }
                input.focus();
            });
        });
    }

    function initPasswordStrength() {
        document.querySelectorAll("[data-password-strength]").forEach(function (input) {
            var meter = document.getElementById(input.getAttribute("data-password-strength"));
            if (!meter) {
                return;
            }
            var bars = meter.querySelectorAll(".strength-bar");
            var label = meter.querySelector("[data-strength-label]");

            function score(value) {
                var points = 0;
                if (value.length >= 8) {
                    points += 1;
                }
                if (/[a-z]/.test(value) && /[A-Z]/.test(value)) {
                    points += 1;
                }
                if (/\d/.test(value)) {
                    points += 1;
                }
                if (/[^A-Za-z0-9]/.test(value)) {
                    points += 1;
                }
                return points;
            }

            function update() {
                var value = input.value;
                var points = value ? score(value) : 0;
                meter.setAttribute("data-score", String(points));
                bars.forEach(function (bar, index) {
                    bar.classList.toggle("is-on", index < points);
                });
                if (label) {
                    var messages = ["Use 8+ characters", "Getting there", "Good password", "Strong password", "Excellent password"];
                    label.textContent = value ? messages[points] : "Use 8+ characters with a number or symbol.";
                }
            }

            input.addEventListener("input", update);
            update();
        });
    }

    function initQuestionSearch() {
        var input = document.querySelector("[data-question-search]");
        if (!input) {
            return;
        }
        var rows = Array.prototype.slice.call(document.querySelectorAll("[data-question-row]"));
        var count = document.querySelector("[data-question-count]");
        var empty = document.querySelector("[data-search-empty]");
        var clear = document.querySelector("[data-search-clear]");

        function filter() {
            var query = input.value.trim().toLowerCase();
            var visible = 0;
            rows.forEach(function (row) {
                var textNode = row.querySelector("[data-question-text]");
                var text = textNode ? textNode.textContent.toLowerCase() : row.textContent.toLowerCase();
                var match = !query || text.indexOf(query) !== -1;
                row.hidden = !match;
                if (match) {
                    visible += 1;
                }
            });
            if (count) {
                count.textContent = query
                    ? visible + " of " + rows.length + " questions"
                    : rows.length + (rows.length === 1 ? " question" : " questions");
            }
            if (empty) {
                empty.hidden = visible > 0 || rows.length === 0;
            }
            if (clear) {
                clear.hidden = !query;
            }
        }

        input.addEventListener("input", filter);
        if (clear) {
            clear.addEventListener("click", function () {
                input.value = "";
                filter();
                input.focus();
            });
        }
        filter();
    }

    function initResultFilters() {
        var buttons = Array.prototype.slice.call(document.querySelectorAll("[data-result-filter]"));
        if (!buttons.length) {
            return;
        }
        var cards = Array.prototype.slice.call(document.querySelectorAll("[data-result-card]"));
        var empty = document.querySelector("[data-result-empty]");

        buttons.forEach(function (button) {
            button.addEventListener("click", function () {
                var filter = button.getAttribute("data-result-filter");
                buttons.forEach(function (other) {
                    var active = other === button;
                    other.classList.toggle("is-active", active);
                    other.setAttribute("aria-pressed", String(active));
                });
                var visible = 0;
                cards.forEach(function (card) {
                    var show = filter === "all" || card.getAttribute("data-result") === filter;
                    card.hidden = !show;
                    if (show) {
                        visible += 1;
                    }
                });
                if (empty) {
                    empty.hidden = visible > 0;
                }
            });
        });
    }

    function initScoreRings() {
        document.querySelectorAll("[data-score-ring]").forEach(function (ring) {
            var value = Number(ring.getAttribute("data-score-ring"));
            if (!Number.isNaN(value)) {
                ring.style.setProperty("--score", String(Math.max(0, Math.min(100, value))));
            }
        });
    }

    function initPrintButtons() {
        document.querySelectorAll("[data-print]").forEach(function (button) {
            button.addEventListener("click", function () {
                window.print();
            });
        });
    }

    function focusFirstInvalid() {
        var invalid = document.querySelector(".is-invalid");
        if (invalid) {
            invalid.focus({ preventScroll: false });
        }
    }

    function init() {
        if (!root.classList.contains("js")) {
            root.classList.add("js");
        }
        initTheme();
        initMobileNavLabel();
        initConfirmDialogs();
        initPasswordToggles();
        initPasswordStrength();
        initQuestionSearch();
        initResultFilters();
        initScoreRings();
        initPrintButtons();
        focusFirstInvalid();
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", init);
    } else {
        init();
    }
})();
