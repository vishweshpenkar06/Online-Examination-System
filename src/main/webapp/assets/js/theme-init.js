(function () {
    "use strict";

    var root = document.documentElement;
    var theme = "light";

    root.classList.add("js");

    try {
        var stored = window.localStorage.getItem("exam-theme");
        if (stored === "dark" || stored === "light") {
            theme = stored;
        } else if (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches) {
            theme = "dark";
        }
    } catch (error) {
        /* Storage can be unavailable in private modes. */
    }

    root.setAttribute("data-theme", theme);

    var accent = "emerald";
    try {
        var storedAccent = window.localStorage.getItem("exam-accent");
        if (storedAccent) { accent = storedAccent; }
    } catch (error) {
        /* Storage can be unavailable in private modes. */
    }
    root.setAttribute("data-accent", accent);
})();
