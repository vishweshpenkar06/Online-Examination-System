<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Exam papers" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Exam builder</p>
        <h1 class="page-title">Exam papers by grade and subject.</h1>
        <p class="page-lede">Create a paper, choose published questions, set the rules, then publish it to the student catalogue.</p>
    </div>
    <a class="btn btn-primary" href="${ctx}/admin/exams/new">
        <svg class="icon" aria-hidden="true"><use href="#i-plus"/></svg>
        Create exam
    </a>
</div>

<c:choose>
    <c:when test="${empty exams}">
        <div class="panel">
            <div class="empty-state">
                <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-file"/></svg></span>
                <h2>No exam papers yet</h2>
                <p>Create the first grade-wise paper from published questions.</p>
                <a class="btn btn-primary" href="${ctx}/admin/exams/new">Create exam</a>
            </div>
        </div>
    </c:when>
    <c:otherwise>
        <div class="panel">
            <div class="table-wrap">
                <table class="data-table">
                    <caption class="visually-hidden">Exam papers</caption>
                    <thead>
                    <tr>
                        <th scope="col">Exam</th>
                        <th scope="col">Grade &amp; subject</th>
                        <th scope="col">Rules</th>
                        <th scope="col">Status</th>
                        <th scope="col" class="cell-actions">Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${exams}" var="exam">
                        <tr>
                            <td data-label="Exam">
                                <span class="question-text"><c:out value="${exam.title}"/></span>
                                <span>${exam.questionCount} questions · ${exam.maxMarks} marks</span>
                            </td>
                            <td data-label="Grade and subject"><c:out value="${exam.gradeLabel}"/><br><c:out value="${exam.subjectName}"/></td>
                            <td data-label="Rules">
                                ${exam.durationMinutes == null ? 'No timer' : exam.durationMinutes} ·
                                ${exam.maxAttempts} attempt${exam.maxAttempts == 1 ? '' : 's'} ·
                                Pass ${exam.passPercent}% ·
                                Negative ${exam.negativeMarking}
                            </td>
                            <td data-label="Status">${exam.status}</td>
                            <td data-label="Actions" class="cell-actions">
                                <a class="icon-btn icon-btn--quiet" href="${ctx}/admin/exams/edit?id=${exam.id}" aria-label="Edit exam: ${fn:escapeXml(exam.title)}"><svg class="icon" aria-hidden="true"><use href="#i-pencil"/></svg></a>
                                <form method="post" action="${ctx}/admin/exams/delete" class="inline-form"
                                      data-confirm="This exam paper will be deleted."
                                      data-confirm-title="Delete this exam?"
                                      data-confirm-button="Delete exam">
                                    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                                    <input type="hidden" name="id" value="${exam.id}">
                                    <button class="icon-btn icon-btn--danger" type="submit" aria-label="Delete exam: ${fn:escapeXml(exam.title)}"><svg class="icon" aria-hidden="true"><use href="#i-trash"/></svg></button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<c:if test="${totalPages > 1}">
    <nav class="toolbar" aria-label="Exam pages">
        <c:if test="${currentPage > 1}"><a class="btn btn-secondary" href="${ctx}/admin/exams?page=${currentPage - 1}">Previous</a></c:if>
        <span>Page ${currentPage} of ${totalPages}</span>
        <c:if test="${currentPage < totalPages}"><a class="btn btn-secondary" href="${ctx}/admin/exams?page=${currentPage + 1}">Next</a></c:if>
    </nav>
</c:if>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
