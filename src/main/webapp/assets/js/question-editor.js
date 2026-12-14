(function () {
    "use strict";

    var editor = document.querySelector("[data-question-editor]");
    if (!editor) {
        return;
    }

    var questionInput = document.getElementById("questionText");
    var questionPreview = editor.querySelector("[data-preview-question]");
    var options = ["A", "B", "C", "D"];

    function optionInput(letter) {
        return document.getElementById("option" + letter);
    }

    function updateQuestion() {
        if (!questionInput || !questionPreview) {
            return;
        }
        var value = questionInput.value.trim();
        questionPreview.textContent = value || "Your question will appear here.";
        questionPreview.classList.toggle("is-placeholder", !value);
    }

    function updateOptions() {
        options.forEach(function (letter) {
            var input = optionInput(letter);
            var preview = editor.querySelector('[data-preview-option="' + letter + '"]');
            if (!input || !preview) {
                return;
            }
            var text = preview.querySelector("[data-preview-text]");
            var value = input.value.trim();
            if (text) {
                text.textContent = value || "Option " + letter;
                text.classList.toggle("is-placeholder", !value);
            }
        });
    }

    function updateCorrect() {
        var selected = editor.querySelector('input[name="correctOption"]:checked');
        var value = selected ? selected.value : null;
        options.forEach(function (letter) {
            var preview = editor.querySelector('[data-preview-option="' + letter + '"]');
            if (!preview) {
                return;
            }
            var correct = value === letter;
            preview.classList.toggle("is-correct", correct);
            var badge = preview.querySelector("[data-preview-correct]");
            if (badge) {
                badge.hidden = !correct;
            }
        });
    }

    if (questionInput) {
        questionInput.addEventListener("input", updateQuestion);
    }
    options.forEach(function (letter) {
        var input = optionInput(letter);
        if (input) {
            input.addEventListener("input", updateOptions);
        }
    });
    editor.querySelectorAll('input[name="correctOption"]').forEach(function (radio) {
        radio.addEventListener("change", updateCorrect);
    });

    updateQuestion();
    updateOptions();
    updateCorrect();
})();
