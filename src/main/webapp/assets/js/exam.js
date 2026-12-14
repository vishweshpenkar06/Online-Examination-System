(function () {
    "use strict";

    var form = document.querySelector("[data-exam-form]");
    if (!form) {
        return;
    }

    var steps = Array.prototype.slice.call(form.querySelectorAll("[data-question-step]"));
    if (!steps.length) {
        return;
    }

    var review = form.querySelector("[data-exam-review]");
    var controls = form.querySelector(".exam-controls");
    var progressFill = document.querySelector("[data-exam-progress-fill]");
    var progressBar = document.querySelector("[data-exam-progress]");
    var counter = document.querySelector("[data-exam-counter]");
    var answeredLabel = document.querySelector("[data-exam-answered]");
    var mapAnswered = form.querySelector("[data-map-answered]");
    var mapChips = Array.prototype.slice.call(form.querySelectorAll("[data-exam-nav]"));
    var prevButton = form.querySelector("[data-exam-prev]");
    var nextButton = form.querySelector("[data-exam-next]");
    var reviewButtons = Array.prototype.slice.call(form.querySelectorAll("[data-exam-review-button]"));
    var reviewSummary = form.querySelector("[data-review-summary]");
    var reviewItems = Array.prototype.slice.call(form.querySelectorAll("[data-review-item]"));
    var submitDialog = document.getElementById("exam-submit-dialog");
    var submitMessage = submitDialog ? submitDialog.querySelector("#exam-submit-message") : null;
    var submitConfirm = submitDialog ? submitDialog.querySelector("[data-exam-dialog-confirm]") : null;
    var submitCancel = submitDialog ? submitDialog.querySelector("[data-exam-dialog-cancel]") : null;
    var current = Math.max(0, Math.min(steps.length - 1, parseInt(form.getAttribute("data-current-index") || "0", 10) || 0));
    var reviewMode = false;
    var submitted = false;
    var saveTimer = null;
    var unsaved = false;
    var flagged = new Set();
    steps.forEach(function (step) {
        var flagButton = step.querySelector("[data-exam-flag]");
        if (flagButton && flagButton.getAttribute("aria-pressed") === "true") {
            flagged.add(Number(step.getAttribute("data-question-id")));
        }
    });

    function scheduleSave() {
        if (!form.getAttribute("data-exam-session")) {
            return;
        }
        unsaved = true;
        window.clearTimeout(saveTimer);
        saveTimer = window.setTimeout(function () {
            var data = new URLSearchParams(new FormData(form));
            data.set("flaggedIds", Array.from(flagged).join(","));
            data.set("currentIndex", String(current));
            var saveUrl = form.getAttribute("action").replace(/\/submit$/, "/save");
            fetch(saveUrl, { method: "POST", body: data, credentials: "same-origin" })
                .then(function () { unsaved = false; })
                .catch(function () {});
        }, 700);
    }

    function selectedInput(step) {
        return step.querySelector('input[type="radio"]:checked');
    }

    function answeredCount() {
        return steps.filter(function (step) {
            return Boolean(selectedInput(step));
        }).length;
    }

    function syncStep(step) {
        var answered = Boolean(selectedInput(step));
        var questionId = Number(step.getAttribute("data-question-id"));
        var flagButton = step.querySelector("[data-exam-flag]");
        step.classList.toggle("is-flagged", flagged.has(questionId));
        if (flagButton) {
            flagButton.setAttribute("aria-pressed", String(flagged.has(questionId)));
            flagButton.classList.toggle("is-flagged", flagged.has(questionId));
        }
        step.classList.toggle("is-answered", answered);
        var state = step.querySelector("[data-question-state]");
        if (state) {
            state.textContent = answered ? "Answered" : "Not answered";
            state.classList.toggle("is-answered", answered);
        }
        step.querySelectorAll(".option").forEach(function (option) {
            var input = option.querySelector('input[type="radio"]');
            option.classList.toggle("is-selected", Boolean(input && input.checked));
        });
    }

    function syncReview() {
        reviewItems.forEach(function (item) {
            var index = Number(item.getAttribute("data-review-item"));
            var answered = Boolean(selectedInput(steps[index]));
            var status = item.querySelector("[data-review-status]");
            item.classList.toggle("is-answered", answered);
            if (status) {
                status.textContent = answered ? "Answered" : "Not answered";
            }
        });
    }

    function syncProgress() {
        var answered = answeredCount();
        var percent = Math.round((answered / steps.length) * 100);
        if (progressFill) {
            progressFill.style.width = percent + "%";
        }
        if (progressBar) {
            progressBar.setAttribute("aria-valuenow", String(answered));
        }
        if (answeredLabel) {
            answeredLabel.textContent = answered + " of " + steps.length + " answered";
        }
        if (mapAnswered) {
            mapAnswered.textContent = answered + " of " + steps.length + " answered";
        }
        mapChips.forEach(function (chip) {
            var index = Number(chip.getAttribute("data-exam-nav"));
            chip.classList.toggle("is-answered", Boolean(selectedInput(steps[index])));
            chip.classList.toggle("is-current", !reviewMode && index === current);
            if (!reviewMode && index === current) {
                chip.setAttribute("aria-current", "step");
            } else {
                chip.removeAttribute("aria-current");
            }
        });
        if (reviewSummary) {
            var unanswered = steps.length - answered;
            reviewSummary.textContent = unanswered === 0
                ? "All " + steps.length + " questions are answered. Check anything you want to change, then submit."
                : answered + " of " + steps.length + " answered. " + unanswered + " unanswered question" + (unanswered === 1 ? "" : "s") + " will be marked incorrect.";
        }
    }

    function syncControls() {
        if (controls) {
            controls.hidden = reviewMode;
        }
        if (prevButton) {
            prevButton.disabled = current === 0;
        }
        if (nextButton) {
            nextButton.hidden = current === steps.length - 1;
        }
        reviewButtons.forEach(function (button) {
            var always = button.hasAttribute("data-exam-review-always");
            button.hidden = !reviewMode && !always && current !== steps.length - 1;
        });
        if (counter) {
            counter.textContent = reviewMode
                ? "Review answers"
                : "Question " + (current + 1) + " of " + steps.length;
        }
    }

    function scrollToTop() {
        var reduce = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
        var top = form.getBoundingClientRect().top + window.scrollY - 96;
        window.scrollTo({ top: Math.max(0, top), behavior: reduce ? "auto" : "smooth" });
    }

    function focusQuestion(index) {
        var title = steps[index].querySelector(".question-title");
        if (title) {
            title.focus({ preventScroll: true });
        }
    }

    function showStep(index, focus) {
        reviewMode = false;
        current = Math.max(0, Math.min(steps.length - 1, index));
        steps.forEach(function (step, stepIndex) {
            var active = stepIndex === current;
            step.hidden = !active;
            step.classList.toggle("is-active", active);
        });
        if (review) {
            review.hidden = true;
        }
        syncStep(steps[current]);
        syncProgress();
        syncControls();
        if (focus) {
            scrollToTop();
            focusQuestion(current);
        }
    }

    function showReview() {
        reviewMode = true;
        steps.forEach(function (step) {
            step.hidden = true;
            step.classList.remove("is-active");
        });
        if (review) {
            review.hidden = false;
            var heading = review.querySelector("h2");
            if (heading) {
                heading.setAttribute("tabindex", "-1");
                heading.focus({ preventScroll: true });
            }
        }
        syncReview();
        syncProgress();
        syncControls();
        scrollToTop();
    }

    function openSubmitDialog() {
        var answered = answeredCount();
        var unanswered = steps.length - answered;
        var message = unanswered === 0
            ? "All " + steps.length + " questions are answered. You cannot change your answers after submitting."
            : "You answered " + answered + " of " + steps.length + " questions. " + unanswered + " unanswered question" + (unanswered === 1 ? "" : "s") + " will be marked incorrect. You cannot change your answers after submitting.";

        if (submitMessage) {
            submitMessage.textContent = message;
        }

        if (!submitDialog || typeof submitDialog.showModal !== "function") {
            if (window.confirm(message)) {
                form.submit();
            }
            return;
        }
        submitDialog.showModal();
    }

    form.addEventListener("change", function (event) {
        var step = event.target.closest("[data-question-step]");
        if (!step) {
            return;
        }
        syncStep(step);
        syncProgress();
        syncReview();
        scheduleSave();
    });

    form.querySelectorAll("[data-exam-flag]").forEach(function (button) {
        button.addEventListener("click", function () {
            var step = button.closest("[data-question-step]");
            var questionId = Number(step.getAttribute("data-question-id"));
            if (flagged.has(questionId)) {
                flagged.delete(questionId);
            } else {
                flagged.add(questionId);
            }
            syncStep(step);
            syncReview();
            scheduleSave();
        });
    });

    form.querySelectorAll("[data-exam-clear]").forEach(function (button) {
        button.addEventListener("click", function () {
            var step = button.closest("[data-question-step]");
            step.querySelectorAll('input[type="radio"]').forEach(function (input) {
                input.checked = false;
            });
            syncStep(step);
            syncProgress();
            syncReview();
            scheduleSave();
        });
    });

    window.addEventListener("beforeunload", function (event) {
        if (!submitted && unsaved) {
            event.preventDefault();
            event.returnValue = "";
        }
    });

    if (prevButton) {
        prevButton.addEventListener("click", function () {
            showStep(current - 1, true);
        });
    }

    if (nextButton) {
        nextButton.addEventListener("click", function () {
            showStep(current + 1, true);
        });
    }

    reviewButtons.forEach(function (button) {
        button.addEventListener("click", showReview);
    });

    mapChips.forEach(function (chip) {
        chip.addEventListener("click", function () {
            showStep(Number(chip.getAttribute("data-exam-nav")), true);
        });
    });

    form.querySelectorAll("[data-review-jump]").forEach(function (button) {
        button.addEventListener("click", function () {
            showStep(Number(button.getAttribute("data-review-jump")), true);
        });
    });

    var backButton = form.querySelector("[data-exam-back]");
    if (backButton) {
        backButton.addEventListener("click", function () {
            showStep(steps.length - 1, true);
        });
    }

    form.querySelectorAll("[data-exam-submit]").forEach(function (button) {
        button.addEventListener("click", openSubmitDialog);
    });

    if (submitCancel) {
        submitCancel.addEventListener("click", function () {
            submitDialog.close();
        });
    }

    if (submitConfirm) {
        submitConfirm.addEventListener("click", function () {
            submitted = true;
            submitDialog.close();
            form.requestSubmit();
        });
    }

    if (submitDialog) {
        submitDialog.addEventListener("click", function (event) {
            if (event.target === submitDialog) {
                submitDialog.close();
            }
        });
    }

    form.addEventListener("submit", function () {
        form.querySelectorAll('button[type="submit"]').forEach(function (button) {
            button.disabled = true;
        });
    });

    var timer = document.querySelector("[data-exam-timer]");
    var timerLabel = timer ? timer.querySelector("[data-exam-timer-label]") : null;
    if (timer && timerLabel) {
        var secondsLeft = parseInt(timer.getAttribute("data-exam-timer"), 10);
        if (Number.isFinite(secondsLeft) && secondsLeft > 0) {
            var announcedFive = secondsLeft <= 300;
            var announcedOne = secondsLeft <= 60;
            var updateTimer = function () {
                var minutes = Math.floor(secondsLeft / 60);
                var seconds = secondsLeft % 60;
                timerLabel.textContent = minutes + ":" + String(seconds).padStart(2, "0") + " remaining";
                timer.classList.toggle("is-low", secondsLeft <= 60);
                if (!announcedFive && secondsLeft <= 300) {
                    announcedFive = true;
                    timer.setAttribute("aria-label", "Five minutes remaining");
                }
                if (!announcedOne && secondsLeft <= 60) {
                    announcedOne = true;
                    timer.setAttribute("aria-label", "One minute remaining");
                }
                if (secondsLeft <= 0) {
                    window.clearInterval(timerId);
                    openSubmitDialog();
                }
                secondsLeft -= 1;
            };
            var timerId = window.setInterval(updateTimer, 1000);
            updateTimer();
        }
    }

    steps.forEach(syncStep);
    showStep(current, false);
})();
