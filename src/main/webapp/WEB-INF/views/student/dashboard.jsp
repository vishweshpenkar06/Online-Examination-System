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
            <p class="page-lede">
                <c:choose>
                    <c:when test="${not empty studentGradeLabel}">Your exams for <strong><c:out value="${studentGradeLabel}"/></strong>.</c:when>
                    <c:otherwise>Choose exams for your class from the catalogue below.</c:otherwise>
                </c:choose>
            </p>
        </div>
    </div>

    <c:if test="${not empty latestResult}">
        <div class="student-grid">
            <section class="panel result-hero" aria-labelledby="latest-title">
                <div class="result-hero-copy">
                    <p class="eyebrow">Latest attempt</p>
                    <h2 class="result-hero-title" id="latest-title"><c:out value="${not empty latestResult.examTitle ? latestResult.examTitle : 'Exam completed'}"/></h2>
                    <p class="result-hero-lede">You scored <fmt:formatNumber value="${latestResult.score}" maxFractionDigits="2"/> marks. Open the report to review answers and explanations where available.</p>
                    <p class="result-date">Submitted <fmt:formatDate value="${latestResult.submittedAt}" pattern="dd MMM yyyy, HH:mm"/></p>
                    <div class="result-hero-actions">
                        <a class="btn btn-primary" href="${ctx}/student/result?resultId=${latestResult.id}">View result<svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg></a>
                    </div>
                </div>
                <div class="score-ring score-ring--large" data-score-ring="${latestResult.percentage}" role="meter" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${latestResult.percentage}" aria-label="${latestResult.percentage} percent">
                    <span>${latestResult.percentage}</span><small>%</small>
                </div>
            </section>

            <aside class="panel" aria-labelledby="history-title">
                <p class="eyebrow">Attempt history</p>
                <h2 class="panel-title" id="history-title">Recent results</h2>
                <ul class="recent-list">
                    <c:forEach items="${results}" var="item" end="4">
                        <li>
                            <div class="recent-copy">
                                <p><c:out value="${not empty item.examTitle ? item.examTitle : 'Exam'}"/></p>
                                <span>Attempt ${item.attemptNo} · ${item.percentage}% · <fmt:formatDate value="${item.submittedAt}" pattern="dd MMM yyyy"/></span>
                            </div>
                            <a class="text-link text-link--small" href="${ctx}/student/result?resultId=${item.id}">Open</a>
                        </li>
                    </c:forEach>
                </ul>
            </aside>
        </div>
    </c:if>

    <section aria-labelledby="catalogue-title">
        <div class="panel-head">
            <div>
                <p class="eyebrow">Exam catalogue</p>
                <h2 class="panel-title" id="catalogue-title">Available for your class</h2>
            </div>
        </div>

        <c:choose>
            <c:when test="${empty studentGrade}">
                <div class="panel"><div class="empty-state">
                    <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-book"/></svg></span>
                    <h2>Class not set</h2>
                    <p>This account does not have a class yet. Register a student account with a class, or ask an administrator to update the catalogue.</p>
                </div></div>
            </c:when>
            <c:when test="${empty exams}">
                <div class="panel"><div class="empty-state">
                    <img class="empty-art" src="${ctx}/assets/img/hero-students.svg" alt="" width="1200" height="760" loading="lazy">
                    <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-clock"/></svg></span>
                    <h2>No published exams yet</h2>
                    <p>Your administrator has not published an exam for ${studentGradeLabel} yet. Check back soon.</p>
                    <a class="btn btn-ghost" href="${ctx}/student/dashboard">Refresh</a>
                </div></div>
            </c:when>
            <c:otherwise>
                <div class="exam-catalogue-grid">
                    <c:forEach items="${exams}" var="exam">
                        <article class="panel exam-catalogue-card subject-card subject-card--${exam.subjectSlug}" data-reveal data-tilt>
                            <p class="eyebrow"><c:out value="${exam.subjectName}"/> · <c:out value="${exam.gradeLabel}"/></p>
                            <h3 class="panel-title"><c:out value="${exam.title}"/></h3>
                            <c:if test="${not empty exam.instructions}"><p class="panel-footnote"><c:out value="${exam.instructions}"/></p></c:if>
                            <dl class="summary-list">
                                <div><dt>Questions</dt><dd>${exam.questionCount}</dd></div>
                                <div><dt>Marks</dt><dd><fmt:formatNumber value="${exam.maxMarks}" maxFractionDigits="2"/></dd></div>
                                <div><dt>Time</dt><dd>${exam.durationMinutes == null ? 'No limit' : exam.durationMinutes}</dd></div>
                                <div><dt>Attempts used</dt><dd>${exam.attemptsUsed} / ${exam.maxAttempts}</dd></div>
                                <div><dt>Pass mark</dt><dd>${exam.passPercent}%</dd></div>
                                <c:if test="${exam.negativeMarking > 0}"><div><dt>Negative</dt><dd>-${exam.negativeMarking}</dd></div></c:if>
                            </dl>
                            <c:choose>
                                <c:when test="${exam.attemptsUsed >= exam.maxAttempts}">
                                    <p class="panel-footnote">No attempts left. Latest score: ${exam.latestPercent}%.</p>
                                    <a class="btn btn-secondary" href="${ctx}/student/result?resultId=${exam.latestResultId}">View latest result</a>
                                </c:when>
                                <c:otherwise>
                                    <a class="btn btn-primary" href="${ctx}/student/exam/start?examId=${exam.id}">${inProgressByExam[exam.id] ? 'Resume exam' : 'Start exam'}<svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg></a>
                                </c:otherwise>
                            </c:choose>
                        </article>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <c:if test="${not empty studentGrade}">
    <section class="panel leaderboard-panel" aria-labelledby="leaderboard-title" data-reveal>
        <div class="panel-head">
            <div>
                <p class="eyebrow">Class leaderboard</p>
                <h2 class="panel-title" id="leaderboard-title">Top scores in <c:out value="${studentGradeLabel}"/></h2>
            </div>
        </div>
        <c:choose>
            <c:when test="${empty leaderboard}">
                <p class="panel-footnote">No scores in your class yet — be the first name on this board.</p>
            </c:when>
            <c:otherwise>
                <ol class="leaderboard-list">
                    <c:forEach items="${leaderboard}" var="item" varStatus="lb">
                        <li>
                            <span class="lb-rank">${lb.count}</span>
                            <span class="lb-copy">
                                <strong><c:out value="${item.studentName}"/></strong>
                                <span><c:out value="${item.examTitle}"/></span>
                            </span>
                            <span class="lb-score">${item.percentage}%</span>
                        </li>
                    </c:forEach>
                </ol>
            </c:otherwise>
        </c:choose>
    </section>
    </c:if>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
