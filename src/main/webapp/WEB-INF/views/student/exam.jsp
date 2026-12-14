<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Exam" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="exam-page page-width">
    <div class="exam-head">
        <div class="exam-head-copy">
            <p class="eyebrow"><c:out value="${not empty exam.gradeLabel ? exam.gradeLabel : 'Online exam'}"/> · <c:out value="${not empty exam.subjectName ? exam.subjectName : 'Exam'}"/></p>
            <h1 class="exam-title"><c:out value="${not empty exam.title ? exam.title : 'Final assessment'}"/></h1>
            <p class="exam-lede"><c:out value="${not empty exam.instructions ? exam.instructions : 'Answer one question at a time. You can move back and forth until you submit.'}"/></p>
        </div>
        <div class="exam-head-meta">
            <span class="meta-chip"><svg class="icon" aria-hidden="true"><use href="#i-file"/></svg>${fn:length(questions)} questions · ${exam.maxMarks} marks</span>
            <c:choose>
                <c:when test="${not empty exam and exam.durationMinutes != null}">
                    <span class="meta-chip" data-exam-timer="${not empty remainingSeconds and remainingSeconds > 0 ? remainingSeconds : exam.durationMinutes * 60}"><svg class="icon" aria-hidden="true"><use href="#i-clock"/></svg><span data-exam-timer-label>${exam.durationMinutes}:00 remaining</span></span>
                </c:when>
                <c:otherwise>
                    <span class="meta-chip"><svg class="icon" aria-hidden="true"><use href="#i-clock"/></svg>No time limit</span>
                </c:otherwise>
            </c:choose>
            <span class="meta-chip"><svg class="icon" aria-hidden="true"><use href="#i-shield"/></svg>${empty exam ? 'One attempt' : exam.maxAttempts} attempt${empty exam or exam.maxAttempts == 1 ? '' : 's'} allowed</span>
            <c:if test="${not empty exam and exam.negativeMarking > 0}"><span class="meta-chip">Negative marking -${exam.negativeMarking}</span></c:if>
            <c:if test="${not empty exam and exam.passPercent > 0}"><span class="meta-chip">Pass ${exam.passPercent}%</span></c:if>
        </div>
    </div>

    <div class="exam-progress">
        <div class="exam-progress-copy">
            <span data-exam-counter aria-live="polite">Question 1 of ${fn:length(questions)}</span>
            <span data-exam-answered>0 of ${fn:length(questions)} answered</span>
        </div>
        <div class="progress-track" role="progressbar" aria-label="Exam progress" data-exam-progress
             aria-valuemin="0" aria-valuemax="${fn:length(questions)}" aria-valuenow="0">
            <span class="progress-fill" data-exam-progress-fill></span>
        </div>
    </div>

    <form method="post" action="${ctx}/student/exam/submit" data-exam-form data-current-index="${currentIndex}" data-exam-session="${examSessionId}">
        <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
        <input type="hidden" name="examSessionId" value="${examSessionId}">
        <input type="hidden" name="currentIndex" value="${currentIndex}" data-current-index-input>

        <div class="exam-layout">
            <div class="exam-main">
                <div class="exam-steps">
                    <c:forEach items="${questions}" var="question" varStatus="loop">
                        <section class="exam-step question-panel ${loop.index == currentIndex ? 'is-active' : ''}"
                                 data-question-step data-question-id="${question.id}" data-index="${loop.index}"
                                 aria-labelledby="q-${question.id}-title">
                            <div class="exam-step-head">
                                <span class="question-count">Question ${loop.count} <span>/ ${fn:length(questions)}</span></span>
                                <span class="question-state" data-question-state>Not answered</span>
                                <button class="btn btn-ghost btn-sm" type="button" data-exam-flag aria-pressed="${fn:contains(flagged, question.id)}">
                                    <svg class="icon" aria-hidden="true"><use href="#i-flag"/></svg><span>Flag</span>
                                </button>
                                <button class="btn btn-ghost btn-sm" type="button" data-exam-clear>Clear</button>
                            </div>
                            <fieldset class="question-fieldset">
                                <legend class="question-title" id="q-${question.id}-title" tabindex="-1"><c:out value="${question.questionText}"/></legend>
                                <div class="option-list">
                                    <label class="option ${selections[question.id] == 'A' ? 'is-selected' : ''}">
                                        <input type="radio" name="q_${question.id}" value="A" id="q${question.id}A" ${selections[question.id] == 'A' ? 'checked' : ''}>
                                        <span class="option-key">A</span>
                                        <span class="option-text"><c:out value="${question.optionA}"/></span>
                                        <span class="option-mark" aria-hidden="true"><svg class="icon"><use href="#i-check"/></svg></span>
                                    </label>
                                    <label class="option ${selections[question.id] == 'B' ? 'is-selected' : ''}">
                                        <input type="radio" name="q_${question.id}" value="B" id="q${question.id}B" ${selections[question.id] == 'B' ? 'checked' : ''}>
                                        <span class="option-key">B</span>
                                        <span class="option-text"><c:out value="${question.optionB}"/></span>
                                        <span class="option-mark" aria-hidden="true"><svg class="icon"><use href="#i-check"/></svg></span>
                                    </label>
                                    <label class="option ${selections[question.id] == 'C' ? 'is-selected' : ''}">
                                        <input type="radio" name="q_${question.id}" value="C" id="q${question.id}C" ${selections[question.id] == 'C' ? 'checked' : ''}>
                                        <span class="option-key">C</span>
                                        <span class="option-text"><c:out value="${question.optionC}"/></span>
                                        <span class="option-mark" aria-hidden="true"><svg class="icon"><use href="#i-check"/></svg></span>
                                    </label>
                                    <label class="option ${selections[question.id] == 'D' ? 'is-selected' : ''}">
                                        <input type="radio" name="q_${question.id}" value="D" id="q${question.id}D" ${selections[question.id] == 'D' ? 'checked' : ''}>
                                        <span class="option-key">D</span>
                                        <span class="option-text"><c:out value="${question.optionD}"/></span>
                                        <span class="option-mark" aria-hidden="true"><svg class="icon"><use href="#i-check"/></svg></span>
                                    </label>
                                </div>
                            </fieldset>
                        </section>
                    </c:forEach>
                </div>

                <div class="exam-controls exam-wizard-only">
                    <button class="btn btn-ghost" type="button" data-exam-prev disabled>
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-left"/></svg>
                        Previous
                    </button>
                    <button class="btn btn-primary" type="button" data-exam-next>
                        Next question
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                    </button>
                    <button class="btn btn-primary" type="button" data-exam-review-button hidden>
                        Review answers
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                    </button>
                </div>

                <section class="exam-review exam-wizard-only" data-exam-review hidden aria-labelledby="review-title">
                    <div class="exam-review-head">
                        <p class="eyebrow">Review</p>
                        <h2 class="exam-review-title" id="review-title">Check every answer.</h2>
                        <p class="exam-review-lede" data-review-summary>Review your answers before submitting.</p>
                    </div>
                    <ol class="exam-review-list">
                        <c:forEach items="${questions}" var="question" varStatus="loop">
                            <li data-review-item="${loop.index}">
                                <span class="review-number">${loop.count}</span>
                                <span class="review-copy">
                                    <strong>Question ${loop.count}</strong>
                                    <span><c:out value="${question.questionText}"/></span>
                                </span>
                                <span class="review-status" data-review-status>Not answered</span>
                                <button class="text-link text-link--small" type="button" data-review-jump="${loop.index}">Review</button>
                            </li>
                        </c:forEach>
                    </ol>
                    <div class="exam-review-actions">
                        <button class="btn btn-ghost" type="button" data-exam-back>
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-left"/></svg>
                            Back to questions
                        </button>
                        <button class="btn btn-primary" type="button" data-exam-submit>
                            Submit exam
                            <svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>
                        </button>
                    </div>
                    <p class="exam-review-note">Unanswered questions score 0. Wrong answers use this exam’s negative marking where set.</p>
                </section>
            </div>

            <aside class="exam-sidebar exam-wizard-only" aria-label="Question map">
                <div class="panel exam-map">
                    <div class="exam-map-head">
                        <p class="eyebrow">Question map</p>
                        <p class="exam-map-count" data-map-answered>0 of ${fn:length(questions)} answered</p>
                    </div>
                    <div class="map-grid">
                        <c:forEach items="${questions}" var="question" varStatus="loop">
                            <button class="map-chip ${loop.index == currentIndex ? 'is-current' : ''}" type="button"
                                    data-exam-nav="${loop.index}" aria-label="Go to question ${loop.count}">${loop.count}</button>
                        </c:forEach>
                    </div>
                    <div class="map-legend">
                        <span><span class="legend-dot legend-dot--current" aria-hidden="true"></span>Current</span>
                        <span><span class="legend-dot legend-dot--answered" aria-hidden="true"></span>Answered</span>
                        <span><span class="legend-dot" aria-hidden="true"></span>Unanswered</span>
                    </div>
                    <button class="btn btn-primary btn-block" type="button" data-exam-review-button data-exam-review-always>
                        Review answers
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                    </button>
                    <p class="map-note">You can move between questions at any time before submitting.</p>
                </div>
            </aside>
        </div>

        <div class="exam-nojs-submit">
            <p>Review all ${fn:length(questions)} questions, then submit.</p>
            <button class="btn btn-primary btn-lg" type="submit">Submit exam</button>
        </div>
    </form>
</div>

<dialog class="confirm-dialog" id="exam-submit-dialog" aria-labelledby="exam-submit-title" aria-describedby="exam-submit-message">
    <div class="dialog-card">
        <span class="dialog-icon" aria-hidden="true">
            <svg class="icon" aria-hidden="true"><use href="#i-file"/></svg>
        </span>
        <h2 class="dialog-title" id="exam-submit-title">Submit the exam?</h2>
        <p class="dialog-copy" id="exam-submit-message">You cannot change your answers after submitting.</p>
        <div class="dialog-actions">
            <button class="btn btn-ghost" type="button" data-exam-dialog-cancel>Keep reviewing</button>
            <button class="btn btn-primary" type="button" data-exam-dialog-confirm>Submit exam</button>
        </div>
    </div>
</dialog>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
