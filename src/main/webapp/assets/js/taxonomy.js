(function () {
    "use strict";

    function fillSelect(select, items, selectedValue, emptyLabel) {
        if (!select) return;
        var current = selectedValue || select.value;
        select.innerHTML = "";
        var empty = document.createElement("option");
        empty.value = "";
        empty.textContent = emptyLabel;
        select.appendChild(empty);
        items.forEach(function (item) {
            var option = document.createElement("option");
            option.value = String(item.id);
            option.textContent = item.name;
            if (String(item.id) === String(current)) {
                option.selected = true;
            }
            select.appendChild(option);
        });
    }

    function load(gradeSelect, subjectSelect, topicSelect) {
        var gradeId = gradeSelect ? gradeSelect.value : "";
        var subjectId = subjectSelect ? subjectSelect.value : "";
        var base = window.location.pathname.split("/admin/")[0];
        var url = base + "/admin/taxonomy-data?gradeId=" + encodeURIComponent(gradeId) + "&subjectId=" + encodeURIComponent(subjectId);
        fetch(url, { credentials: "same-origin" })
            .then(function (response) { return response.json(); })
            .then(function (data) {
                fillSelect(subjectSelect, data.subjects || [], subjectId, "Not assigned");
                fillSelect(topicSelect, data.topics || [], topicSelect ? topicSelect.value : "", "No topic");
            })
            .catch(function () {});
    }

    function wire(gradeId, subjectId, topicId) {
        var gradeSelect = document.getElementById(gradeId);
        var subjectSelect = document.getElementById(subjectId);
        var topicSelect = document.getElementById(topicId);
        if (!gradeSelect || !subjectSelect) return;
        gradeSelect.addEventListener("change", function () { load(gradeSelect, subjectSelect, topicSelect); });
        subjectSelect.addEventListener("change", function () { load(gradeSelect, subjectSelect, topicSelect); });
    }

    wire("gradeId", "subjectId", "topicId");
    wire("topicGrade", "topicSubject", null);
    wire("assignGrade", "assignSubject", null);
})();
