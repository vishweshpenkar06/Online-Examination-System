<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Admin dashboard" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Administrator workspace</p>
        <h1 class="page-title">The exam at a glance.</h1>
        <p class="page-lede">Keep the question bank healthy and see what students will meet when they sign in.</p>
    </div>
    <a class="btn btn-primary" href="${ctx}/admin/questions/new">
        <svg class="icon" aria-hidden="true"><use href="#i-plus"/></svg>
        Add question
    </a>
</div>

<div class="stat-grid">
    <article class="stat-card" data-reveal data-tilt>
        <p class="stat-label">Questions in bank</p>
        <p class="stat-value" data-count="${questionCount}">${questionCount}</p>
        <p class="stat-note">Published questions feed grade-wise exam papers.</p>
        <a class="text-link text-link--small" href="${ctx}/admin/questions">Manage question bank <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg></a>
    </article>
    <article class="stat-card" data-reveal data-tilt>
        <p class="stat-label">Registered students</p>
        <p class="stat-value" data-count="${studentCount}">${studentCount}</p>
        <p class="stat-note">Students can register from the public site.</p>
        <a class="text-link text-link--small" href="${ctx}/admin/users">Manage users <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg></a>
    </article>
    <article class="stat-card stat-card--accent" data-reveal data-tilt>
        <p class="stat-label">Exam papers</p>
        <p class="stat-value" data-count="${examCount}">${examCount}</p>
        <p class="stat-note">Grade and subject papers built from the question bank.</p>
        <a class="text-link text-link--small" href="${ctx}/admin/exams">Build exam papers <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg></a>
    </article>
</div>

<div class="admin-grid">
    <section class="panel" aria-labelledby="recent-title">
        <div class="panel-head">
            <div>
                <p class="eyebrow">Question bank</p>
                <h2 class="panel-title" id="recent-title">Recently added</h2>
            </div>
            <a class="text-link text-link--small" href="${ctx}/admin/questions">View all <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg></a>
        </div>
        <c:choose>
            <c:when test="${empty questions}">
                <div class="empty-state">
                    <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-plus"/></svg></span>
                    <h3>No questions yet</h3>
                    <p>The exam needs at least one question before a student can begin.</p>
                    <a class="btn btn-primary" href="${ctx}/admin/questions/new">Add the first question</a>
                </div>
            </c:when>
            <c:otherwise>
                <ul class="recent-list">
                    <c:forEach items="${questions}" var="question" end="4">
                        <li>
                            <div class="recent-copy">
                                <p><c:out value="${question.questionText}"/></p>
                                <span><c:out value="${not empty question.gradeLabel ? question.gradeLabel : 'Unassigned'}"/> · <c:out value="${not empty question.subjectName ? question.subjectName : 'No subject'}"/> · Correct <strong>${question.correctOption}</strong></span>
                            </div>
                            <a class="icon-btn icon-btn--quiet" href="${ctx}/admin/questions/edit?id=${question.id}"
                               aria-label="Edit question: ${fn:escapeXml(question.questionText)}">
                                <svg class="icon" aria-hidden="true"><use href="#i-pencil"/></svg>
                            </a>
                        </li>
                    </c:forEach>
                </ul>
            </c:otherwise>
        </c:choose>
    </section>

    <aside class="panel panel--quiet" aria-labelledby="ready-title">
        <p class="eyebrow">Exam readiness</p>
        <h2 class="panel-title" id="ready-title">Ready when you are.</h2>
        <ul class="check-list">
            <li class="${questionCount > 0 ? 'is-done' : 'is-todo'}">
                <svg class="icon" aria-hidden="true"><use href="${questionCount > 0 ? '#i-check-circle' : '#i-info'}"/></svg>
                <span>${questionCount > 0 ? 'Question bank has questions' : 'Question bank is empty'}</span>
            </li>
            <li class="is-done">
                <svg class="icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
                <span>Student registration is open</span>
            </li>
            <li class="${examCount > 0 ? 'is-done' : 'is-todo'}">
                <svg class="icon" aria-hidden="true"><use href="${examCount > 0 ? '#i-check-circle' : '#i-info'}"/></svg>
                <span>${examCount > 0 ? 'Exam papers are ready' : 'Create an exam paper'}</span>
            </li>
            <li class="is-done">
                <svg class="icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
                <span>Attempt limits are set per exam</span>
            </li>
        </ul>
        <p class="panel-footnote">Changes to the question bank apply to the next exam immediately.</p>
    </aside>
</div>

<section class="panel admin-latest" aria-labelledby="latest-results-title" data-reveal>
    <div class="panel-head">
        <div>
            <p class="eyebrow">Results</p>
            <h2 class="panel-title" id="latest-results-title">Latest submissions</h2>
        </div>
        <a class="text-link text-link--small" href="${ctx}/admin/results">View all results <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg></a>
    </div>
    <c:choose>
        <c:when test="${empty recentResults}">
            <div class="empty-state">
                <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-target"/></svg></span>
                <h3>No results yet</h3>
                <p>Student submissions will appear here as soon as exams are taken.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data-table">
                    <thead><tr><th>Student</th><th>Exam</th><th>Score</th><th>Percent</th><th>Submitted</th></tr></thead>
                    <tbody>
                    <c:forEach items="${recentResults}" var="item">
                        <tr>
                            <td><c:out value="${item.studentName}"/></td>
                            <td><c:out value="${item.examTitle}"/></td>
                            <td><fmt:formatNumber value="${item.score}" maxFractionDigits="2"/> / <fmt:formatNumber value="${item.maxMarks}" maxFractionDigits="2"/></td>
                            <td><strong>${item.percentage}%</strong></td>
                            <td><fmt:formatDate value="${item.submittedAt}" pattern="dd MMM yyyy, HH:mm"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
