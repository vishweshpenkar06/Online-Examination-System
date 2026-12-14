<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="${requestScope.formTitle}" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Exam builder</p>
        <h1 class="page-title"><c:out value="${requestScope.formTitle}"/></h1>
        <p class="page-lede">Set the grade and subject first, then choose published questions and exam rules.</p>
    </div>
    <a class="text-link" href="${ctx}/admin/exams"><svg class="icon" aria-hidden="true"><use href="#i-arrow-left"/></svg>Back to exams</a>
</div>

<form method="post" action="${ctx}${requestScope.formAction}" class="editor-layout">
    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
    <c:if test="${exam.id > 0}"><input type="hidden" name="id" value="${exam.id}"></c:if>

    <div class="panel editor-panel">
        <div class="panel-head"><div><p class="eyebrow">Paper details</p><h2 class="panel-title">What will students take?</h2></div></div>

        <div class="field">
            <label class="form-label" for="title">Exam title</label>
            <input class="form-control ${not empty errors.title ? 'is-invalid' : ''}" id="title" name="title" value="${fn:escapeXml(exam.title)}" maxlength="180" required>
            <c:if test="${not empty errors.title}"><p class="field-error"><c:out value="${errors.title}"/></p></c:if>
        </div>

        <div class="field-group">
            <p class="field-group-title">Grade and subject</p>
            <div class="option-fields">
                <div class="field">
                    <label class="form-label" for="gradeId">Grade</label>
                    <select class="form-control" id="gradeId" name="gradeId" required>
                        <c:forEach items="${grades}" var="grade"><option value="${grade.id}" ${exam.gradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/></option></c:forEach>
                    </select>
                    <c:if test="${not empty errors.gradeId}"><p class="field-error"><c:out value="${errors.gradeId}"/></p></c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="subjectId">Subject</label>
                    <select class="form-control" id="subjectId" name="subjectId" required>
                        <c:forEach items="${subjects}" var="subject"><option value="${subject.id}" ${exam.subjectId == subject.id ? 'selected' : ''}><c:out value="${subject.name}"/></option></c:forEach>
                    </select>
                    <c:if test="${not empty errors.subjectId}"><p class="field-error"><c:out value="${errors.subjectId}"/></p></c:if>
                </div>
            </div>
            <p class="field-group-hint">Changing grade or subject refreshes the available subjects. Reload the form to refresh the question pool for a new pair.</p>
        </div>

        <div class="field">
            <label class="form-label" for="instructions">Instructions</label>
            <textarea class="form-control" id="instructions" name="instructions" rows="4" maxlength="5000"><c:out value="${exam.instructions}"/></textarea>
        </div>

        <div class="field-group">
            <p class="field-group-title">Rules</p>
            <div class="option-fields">
                <div class="field"><label class="form-label" for="durationMinutes">Duration (minutes, blank = none)</label><input class="form-control" type="number" id="durationMinutes" name="durationMinutes" min="1" max="600" value="${exam.durationMinutes}"></div>
                <div class="field"><label class="form-label" for="maxAttempts">Max attempts</label><input class="form-control" type="number" id="maxAttempts" name="maxAttempts" min="1" max="20" value="${exam.maxAttempts > 0 ? exam.maxAttempts : 1}"></div>
                <div class="field"><label class="form-label" for="passPercent">Pass percent</label><input class="form-control" type="number" id="passPercent" name="passPercent" min="0" max="100" value="${exam.passPercent}"></div>
                <div class="field"><label class="form-label" for="negativeMarking">Negative marking</label><input class="form-control" type="number" id="negativeMarking" name="negativeMarking" min="0" step="0.25" value="${exam.negativeMarking}"></div>
                <div class="field">
                    <label class="form-label" for="resultMode">Result visibility</label>
                    <select class="form-control" id="resultMode" name="resultMode">
                        <option value="IMMEDIATE" ${exam.resultMode == 'IMMEDIATE' ? 'selected' : ''}>Immediate review</option>
                        <option value="SCORE_ONLY" ${exam.resultMode == 'SCORE_ONLY' ? 'selected' : ''}>Score only</option>
                        <option value="HIDDEN" ${exam.resultMode == 'HIDDEN' ? 'selected' : ''}>Hidden</option>
                    </select>
                </div>
                <div class="field">
                    <label class="form-label" for="examStatus">Status</label>
                    <select class="form-control" id="examStatus" name="status">
                        <option value="DRAFT" ${exam.status == 'DRAFT' ? 'selected' : ''}>Draft</option>
                        <option value="PUBLISHED" ${exam.status == 'PUBLISHED' ? 'selected' : ''}>Published</option>
                        <option value="ARCHIVED" ${exam.status == 'ARCHIVED' ? 'selected' : ''}>Archived</option>
                    </select>
                </div>
                <fmt:formatDate value="${exam.startsAt}" pattern="yyyy-MM-dd'T'HH:mm" var="startsValue"/>
                <fmt:formatDate value="${exam.endsAt}" pattern="yyyy-MM-dd'T'HH:mm" var="endsValue"/>
                <div class="field"><label class="form-label" for="startsAt">Starts at</label><input class="form-control" type="datetime-local" id="startsAt" name="startsAt" value="${startsValue}"></div>
                <div class="field"><label class="form-label" for="endsAt">Ends at</label><input class="form-control" type="datetime-local" id="endsAt" name="endsAt" value="${endsValue}"></div>
            </div>
            <label class="correct-choice"><input type="checkbox" name="shuffleQuestions" ${exam.shuffleQuestions ? 'checked' : ''}><span class="choice-key">Q</span><span class="choice-copy"><strong>Shuffle questions</strong><span>Random order per student</span></span></label>
            <label class="correct-choice"><input type="checkbox" name="shuffleOptions" ${exam.shuffleOptions ? 'checked' : ''}><span class="choice-key">A</span><span class="choice-copy"><strong>Shuffle options</strong><span>Random option order per student</span></span></label>
            <c:if test="${not empty errors.questionIds}"><p class="field-error"><c:out value="${errors.questionIds}"/></p></c:if>
        </div>

        <div class="form-actions">
            <button class="btn btn-primary" type="submit"><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Save exam</button>
            <a class="btn btn-ghost" href="${ctx}/admin/exams">Cancel</a>
        </div>
    </div>

    <aside class="panel panel--quiet" aria-label="Question pool">
        <p class="eyebrow">Question pool</p>
        <h2 class="panel-title">Choose questions</h2>
        <p class="panel-footnote">Only published questions for this grade and subject can be added.</p>
        <div class="toolbar">
            <label class="search-field" for="pool-search"><svg class="icon" aria-hidden="true"><use href="#i-search"/></svg><span class="visually-hidden">Search question pool</span><input type="search" id="pool-search" data-pool-search placeholder="Search pool"></label>
            <button class="btn btn-secondary btn-sm" type="button" data-pool-select-all>Select visible</button>
            <button class="btn btn-ghost btn-sm" type="button" data-pool-clear>Clear</button>
            <span class="toolbar-count"><span data-pool-count>0 selected</span> · <span data-pool-total>0 marks</span></span>
        </div>
        <c:choose>
            <c:when test="${empty questionPool}">
                <div class="empty-state"><h3>No published questions</h3><p>Add published questions for this grade and subject first.</p></div>
            </c:when>
            <c:otherwise>
                <ul class="recent-list" data-question-pool>
                    <c:forEach items="${questionPool}" var="question">
                        <li data-pool-item data-marks="${question.marks}" data-pool-text="${fn:escapeXml(question.questionText)} ${fn:escapeXml(question.topicName)}">
                            <label class="correct-choice">
                                <input type="checkbox" name="questionIds" value="${question.id}" ${fn:contains(selectedQuestionIds, question.id) ? 'checked' : ''}>
                                <span class="choice-copy"><strong><c:out value="${question.questionText}"/></strong><span><c:out value="${question.topicName}"/> · <c:out value="${question.difficulty}"/> · ${question.marks} mark${question.marks == 1 ? '' : 's'}</span></span>
                            </label>
                            <button class="btn btn-ghost btn-sm" type="button" data-pool-move="up" aria-label="Move question up">Up</button>
                            <button class="btn btn-ghost btn-sm" type="button" data-pool-move="down" aria-label="Move question down">Down</button>
                        </li>
                    </c:forEach>
                </ul>
            </c:otherwise>
        </c:choose>
    </aside>
</form>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
