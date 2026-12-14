<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Your result" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="result-page page-width">
    <div class="result-head">
        <div class="result-head-copy">
            <p class="eyebrow">Exam result</p>
            <h1 class="result-title">Here is how you did.</h1>
            <p class="result-lede">Submitted <fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy, HH:mm"/> · Java &amp; OOP</p>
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
            <p class="result-big">${result.score}<span>/ ${result.total}</span></p>
            <p class="result-percent">${result.percentage}% correct</p>
        </div>
        <div class="score-ring score-ring--result" data-score-ring="${result.percentage}" aria-label="${result.percentage} percent">
            <span>${result.percentage}</span><small>%</small>
        </div>
        <div class="result-summary-grid">
            <div><span>Correct</span><strong>${result.score}</strong></div>
            <div><span>Incorrect</span><strong>${result.total - result.score}</strong></div>
            <div><span>Questions</span><strong>${result.total}</strong></div>
        </div>
    </section>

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
                Correct <span>${result.score}</span>
            </button>
            <button class="filter-chip" type="button" data-result-filter="incorrect" aria-pressed="false">
                Incorrect <span>${result.total - result.score}</span>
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
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
