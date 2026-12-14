<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Student dashboard" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="student-page page-width">
<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Student workspace</p>
        <h1 class="page-title">Welcome back, <span class="title-accent"><c:out value="${sessionScope.userName}"/></span>.</h1>
        <p class="page-lede">Your exam, your pace, and a clear result at the end.</p>
    </div>
</div>

<c:choose>
    <c:when test="${not empty result}">
        <div class="student-grid">
            <section class="panel result-hero" aria-labelledby="result-title">
                <div class="result-hero-copy">
                    <p class="eyebrow">Exam completed</p>
                    <h2 class="result-hero-title" id="result-title">You scored ${result.score} out of ${result.total}.</h2>
                    <p class="result-hero-lede">Your result is saved. Open the full review to see every answer beside the correct one.</p>
                    <p class="result-date">Submitted <fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy, HH:mm"/></p>
                    <div class="result-hero-actions">
                        <a class="btn btn-primary" href="${ctx}/student/result">
                            View full result
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                        </a>
                    </div>
                </div>
                <div class="score-ring score-ring--large" data-score-ring="${result.percentage}" aria-label="${result.percentage} percent">
                    <span>${result.percentage}</span><small>%</small>
                </div>
            </section>

            <aside class="panel result-summary" aria-label="Result summary">
                <p class="eyebrow">At a glance</p>
                <h2 class="panel-title">Your attempt</h2>
                <dl class="summary-list">
                    <div><dt>Correct</dt><dd>${result.score}</dd></div>
                    <div><dt>Incorrect</dt><dd>${result.total - result.score}</dd></div>
                    <div><dt>Total questions</dt><dd>${result.total}</dd></div>
                </dl>
                <p class="panel-footnote">Your answers are final. You can return to this result at any time.</p>
            </aside>
        </div>
    </c:when>

    <c:when test="${questionCount == 0}">
        <div class="panel">
            <div class="empty-state">
                <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-clock"/></svg></span>
                <h2>The exam is being prepared</h2>
                <p>An administrator needs to add questions before the exam can begin. Check back shortly.</p>
                <a class="btn btn-ghost" href="${ctx}/student/dashboard">Refresh dashboard</a>
            </div>
        </div>
    </c:when>

    <c:otherwise>
        <div class="student-grid">
            <section class="exam-ready" aria-labelledby="exam-ready-title">
                <p class="eyebrow eyebrow--light">Exam ready</p>
                <h2 class="exam-ready-title" id="exam-ready-title">Your Java &amp; OOP exam.</h2>
                <p class="exam-ready-lede">
                    Ten multiple-choice questions covering core Java and object-oriented concepts.
                    Take your time, answer every question, and review before you submit.
                </p>
                <div class="exam-meta-grid">
                    <div><span class="meta-label">Questions</span><strong>${questionCount}</strong></div>
                    <div><span class="meta-label">Time limit</span><strong>None</strong></div>
                    <div><span class="meta-label">Attempts</span><strong>One</strong></div>
                </div>
                <div class="exam-ready-foot">
                    <a class="btn btn-light btn-lg" href="${ctx}/student/exam">
                        Begin exam
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                    </a>
                    <p>You will review your answers before submitting.</p>
                </div>
            </section>

            <aside class="panel" aria-labelledby="before-title">
                <p class="eyebrow">Before you begin</p>
                <h2 class="panel-title" id="before-title">Three things to know.</h2>
                <ul class="plain-list">
                    <li>
                        <span class="plain-list-icon" aria-hidden="true"><svg class="icon"><use href="#i-check"/></svg></span>
                        <div><strong>Answer all ten questions.</strong><p>Unanswered questions are marked incorrect.</p></div>
                    </li>
                    <li>
                        <span class="plain-list-icon" aria-hidden="true"><svg class="icon"><use href="#i-check"/></svg></span>
                        <div><strong>Review before you submit.</strong><p>The question map shows what still needs an answer.</p></div>
                    </li>
                    <li>
                        <span class="plain-list-icon" aria-hidden="true"><svg class="icon"><use href="#i-check"/></svg></span>
                        <div><strong>Submit once.</strong><p>Your answers cannot be changed after submission.</p></div>
                    </li>
                </ul>
            </aside>
        </div>
    </c:otherwise>
</c:choose>

</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
