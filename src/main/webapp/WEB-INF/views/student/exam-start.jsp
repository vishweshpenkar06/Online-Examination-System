<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="${exam.title}" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="exam-page page-width">
    <div class="exam-head">
        <div class="exam-head-copy">
            <p class="eyebrow"><c:out value="${exam.gradeLabel}"/> · <c:out value="${exam.subjectName}"/></p>
            <h1 class="exam-title"><c:out value="${exam.title}"/></h1>
            <p class="exam-lede"><c:out value="${exam.instructions}"/></p>
        </div>
    </div>

    <section class="panel" aria-labelledby="start-title">
        <p class="eyebrow">Before you begin</p>
        <h2 class="panel-title" id="start-title">${not empty inProgress ? 'Resume your attempt' : 'Exam instructions'}</h2>
        <dl class="summary-list">
            <div><dt>Questions</dt><dd>${exam.questionCount}</dd></div>
            <div><dt>Total marks</dt><dd>${exam.maxMarks}</dd></div>
            <div><dt>Duration</dt><dd>${exam.durationMinutes == null ? 'No limit' : exam.durationMinutes}</dd></div>
            <div><dt>Pass mark</dt><dd>${exam.passPercent}%</dd></div>
            <div><dt>Negative marking</dt><dd>${exam.negativeMarking}</dd></div>
            <div><dt>Attempts</dt><dd>${exam.maxAttempts}</dd></div>
            <c:if test="${not empty inProgress}">
                <div><dt>Answered so far</dt><dd>${answeredCount}</dd></div>
                <div><dt>Time remaining</dt><dd>${remainingSeconds}</dd></div>
            </c:if>
        </dl>
        <p class="panel-footnote">Your answers are saved while you work. You can review and change answers until you submit.</p>
        <form method="post" action="${ctx}/student/exam/start" class="form-actions">
            <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
            <input type="hidden" name="examId" value="${exam.id}">
            <button class="btn btn-primary btn-lg" type="submit">
                ${not empty inProgress ? 'Resume exam' : 'Start exam'}
                <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
            </button>
            <a class="btn btn-ghost" href="${ctx}/student/dashboard">Back to catalogue</a>
        </form>
    </section>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
