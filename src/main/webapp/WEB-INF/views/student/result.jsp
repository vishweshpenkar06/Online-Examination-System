<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Your result" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="result-page page-width" data-celebrate="${result.passed ? 'true' : 'false'}">
    <div class="result-head">
        <div class="result-head-copy">
            <p class="eyebrow">Exam result</p>
            <h1 class="result-title">Here is how you did.</h1>
            <p class="result-lede">Submitted <fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy, HH:mm"/> · <c:out value="${not empty exam.gradeLabel ? exam.gradeLabel : result.gradeLabel}"/> · <c:out value="${not empty exam.subjectName ? exam.subjectName : result.subjectName}"/> · Attempt ${result.attemptNo}</p>
        </div>
        <div class="result-head-actions">
            <button class="btn btn-ghost" type="button" data-print>
                <svg class="icon" aria-hidden="true"><use href="#i-printer"/></svg>
                Print result
            </button>
            <a class="btn btn-secondary" href="${ctx}/student/dashboard">Back to dashboard</a>
        </div>
    </div>

    <section class="result-score-panel" aria-label="Final score">
        <div class="result-score-copy">
            <p class="eyebrow eyebrow--light">Final score</p>
            <p class="result-big"><fmt:formatNumber value="${result.score}" maxFractionDigits="2"/><span>/ <fmt:formatNumber value="${result.maxMarks}" maxFractionDigits="2"/></span></p>
            <p class="result-percent">${result.percentage}% · ${result.passed ? 'Passed' : 'Not passed yet'}</p>
        </div>
        <div class="score-ring score-ring--result" data-score-ring="${result.percentage}" role="meter" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${result.percentage}" aria-label="${result.percentage} percent">
            <span>${result.percentage}</span><small>%</small>
        </div>
        <div class="result-summary-grid">
            <div><span>Correct</span><strong>${correctCount}</strong></div>
            <div><span>Incorrect</span><strong>${incorrectCount}</strong></div>
            <div><span>Questions</span><strong>${result.total}</strong></div>
        </div>
    </section>

    <c:set var="showReview" value="${empty exam or exam.resultMode == 'IMMEDIATE'}"/>
    <c:if test="${not empty topicStats}">
        <section class="panel result-topic-panel" aria-labelledby="topic-title">
            <p class="eyebrow">Topic performance</p>
            <h2 class="panel-title" id="topic-title">Where to revise next</h2>
            <ul class="check-list">
                <c:forEach items="${topicStats}" var="topic">
                    <li class="${topic.percent >= 50 ? 'is-done' : 'is-todo'}">
                        <svg class="icon" aria-hidden="true"><use href="${topic.percent >= 50 ? '#i-check-circle' : '#i-info'}"/></svg>
                        <span><c:out value="${topic.name}"/> — ${topic.correct}/${topic.total} (${topic.percent}%)</span>
                        <span class="topic-bar" data-pct="${topic.percent}" aria-hidden="true"><span></span></span>
                    </li>
                </c:forEach>
            </ul>
        </section>
    </c:if>

    <c:choose>
        <c:when test="${not showReview}">
            <div class="panel result-topic-panel">
                <div class="empty-state">
                    <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-shield"/></svg></span>
                    <h2>Answer review is not available</h2>
                    <p>This exam shows ${exam.resultMode == 'SCORE_ONLY' ? 'score only' : 'a hidden result'} for now.</p>
                </div>
            </div>
        </c:when>
        <c:otherwise>
    <div class="result-toolbar">
        <div>
            <p class="eyebrow">Answer review</p>
            <h2 class="section-title-sm">Every answer, side by side.</h2>
        </div>
        <div class="filter-tabs" role="group" aria-label="Filter answers">
            <button class="filter-chip is-active" type="button" data-result-filter="all" aria-pressed="true">
                All <span>${fn:length(answers)}</span>
            </button>
            <button class="filter-chip" type="button" data-result-filter="correct" aria-pressed="false">
                Correct <span>${correctCount}</span>
            </button>
            <button class="filter-chip" type="button" data-result-filter="incorrect" aria-pressed="false">
                Incorrect <span>${incorrectCount}</span>
            </button>
        </div>
    </div>

    <c:choose>
        <c:when test="${empty answers}">
            <div class="panel">
                <div class="empty-state">
                    <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-alert"/></svg></span>
                    <h2>No answers recorded</h2>
                    <p>There are no answers to review for this attempt.</p>
                    <a class="btn btn-primary" href="${ctx}/student/dashboard">Back to dashboard</a>
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <div class="review-stack">
                <c:forEach items="${answers}" var="answer">
                    <article class="review-card ${answer.correct ? 'is-correct' : 'is-incorrect'}"
                             data-result-card data-result="${answer.correct ? 'correct' : 'incorrect'}">
                        <div class="review-card-head">
                            <div class="review-card-meta">
                                <p class="review-question-no">Question ${answer.questionNo}</p>
                                <span class="review-badge">
                                    <svg class="icon" aria-hidden="true"><use href="${answer.correct ? '#i-check-circle' : '#i-x'}"/></svg>
                                    ${answer.correct ? 'Correct' : 'Incorrect'}
                                </span>
                            </div>
                        </div>
                        <h3 class="review-question"><c:out value="${answer.questionText}"/></h3>
                        <c:if test="${empty answer.selectedOption}">
                            <p class="review-note">You left this question unanswered.</p>
                        </c:if>
                        <ul class="review-options">
                            <li class="${answer.correctOption == 'A' ? 'is-correct-answer' : ''} ${answer.selectedOption == 'A' ? 'is-selected' : ''}">
                                <span class="option-key">A</span>
                                <span class="option-text"><c:out value="${answer.optionA}"/></span>
                                <c:if test="${answer.correctOption == 'A' or answer.selectedOption == 'A'}">
                                    <span class="option-tag ${answer.correctOption == 'A' ? 'is-correct' : 'is-wrong'}">
                                        <c:choose>
                                            <c:when test="${answer.correctOption == 'A' and answer.selectedOption == 'A'}">
                                                <svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Your answer · Correct
                                            </c:when>
                                            <c:when test="${answer.correctOption == 'A'}">Correct answer</c:when>
                                            <c:otherwise><svg class="icon" aria-hidden="true"><use href="#i-x"/></svg>Your answer</c:otherwise>
                                        </c:choose>
                                    </span>
                                </c:if>
                            </li>
                            <li class="${answer.correctOption == 'B' ? 'is-correct-answer' : ''} ${answer.selectedOption == 'B' ? 'is-selected' : ''}">
                                <span class="option-key">B</span>
                                <span class="option-text"><c:out value="${answer.optionB}"/></span>
                                <c:if test="${answer.correctOption == 'B' or answer.selectedOption == 'B'}">
                                    <span class="option-tag ${answer.correctOption == 'B' ? 'is-correct' : 'is-wrong'}">
                                        <c:choose>
                                            <c:when test="${answer.correctOption == 'B' and answer.selectedOption == 'B'}">
                                                <svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Your answer · Correct
                                            </c:when>
                                            <c:when test="${answer.correctOption == 'B'}">Correct answer</c:when>
                                            <c:otherwise><svg class="icon" aria-hidden="true"><use href="#i-x"/></svg>Your answer</c:otherwise>
                                        </c:choose>
                                    </span>
                                </c:if>
                            </li>
                            <li class="${answer.correctOption == 'C' ? 'is-correct-answer' : ''} ${answer.selectedOption == 'C' ? 'is-selected' : ''}">
                                <span class="option-key">C</span>
                                <span class="option-text"><c:out value="${answer.optionC}"/></span>
                                <c:if test="${answer.correctOption == 'C' or answer.selectedOption == 'C'}">
                                    <span class="option-tag ${answer.correctOption == 'C' ? 'is-correct' : 'is-wrong'}">
                                        <c:choose>
                                            <c:when test="${answer.correctOption == 'C' and answer.selectedOption == 'C'}">
                                                <svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Your answer · Correct
                                            </c:when>
                                            <c:when test="${answer.correctOption == 'C'}">Correct answer</c:when>
                                            <c:otherwise><svg class="icon" aria-hidden="true"><use href="#i-x"/></svg>Your answer</c:otherwise>
                                        </c:choose>
                                    </span>
                                </c:if>
                            </li>
                            <li class="${answer.correctOption == 'D' ? 'is-correct-answer' : ''} ${answer.selectedOption == 'D' ? 'is-selected' : ''}">
                                <span class="option-key">D</span>
                                <span class="option-text"><c:out value="${answer.optionD}"/></span>
                                <c:if test="${answer.correctOption == 'D' or answer.selectedOption == 'D'}">
                                    <span class="option-tag ${answer.correctOption == 'D' ? 'is-correct' : 'is-wrong'}">
                                        <c:choose>
                                            <c:when test="${answer.correctOption == 'D' and answer.selectedOption == 'D'}">
                                                <svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Your answer · Correct
                                            </c:when>
                                            <c:when test="${answer.correctOption == 'D'}">Correct answer</c:when>
                                            <c:otherwise><svg class="icon" aria-hidden="true"><use href="#i-x"/></svg>Your answer</c:otherwise>
                                        </c:choose>
                                    </span>
                                </c:if>
                            </li>
                        </ul>
                        <p class="panel-footnote"><c:out value="${not empty answer.subjectName ? answer.subjectName : 'General'}"/> · <c:out value="${not empty answer.topicName ? answer.topicName : 'General'}"/> · Marks awarded <fmt:formatNumber value="${answer.marksAwarded}" maxFractionDigits="2"/> / <fmt:formatNumber value="${answer.questionMarks}" maxFractionDigits="2"/></p>
                        <c:if test="${not empty answer.explanation}">
                            <p class="review-note">Explanation: <c:out value="${answer.explanation}"/></p>
                        </c:if>
                    </article>
                </c:forEach>
            </div>

            <div class="empty-state empty-state--search" data-result-empty hidden>
                <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-search"/></svg></span>
                <h2>No answers in this filter</h2>
                <p>Try another filter to see the rest of your review.</p>
            </div>
        </c:otherwise>
    </c:choose>
        </c:otherwise>
    </c:choose>
<c:if test="${result.passed}">
<section class="certificate" aria-hidden="true">
    <p class="cert-eyebrow">ExamPortal Certificate of Achievement</p>
    <h2 class="cert-title">Well done, <c:out value="${result.studentName}"/>!</h2>
    <p class="cert-body">for completing <strong><c:out value="${not empty exam.title ? exam.title : result.examTitle}"/></strong> with a score of <strong>${result.percentage}%</strong></p>
    <p class="cert-meta"><c:out value="${not empty exam.gradeLabel ? exam.gradeLabel : result.gradeLabel}"/> · <c:out value="${not empty exam.subjectName ? exam.subjectName : result.subjectName}"/> · <fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy"/></p>
</section>
</c:if>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
