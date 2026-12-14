<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Results" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Analytics</p>
        <h1 class="page-title">Student results.</h1>
        <p class="page-lede">Filter attempts by grade, subject, or exam. ${attemptCount} attempts · Average ${averagePercent}% · Passed ${passCount}.</p>
    </div>
</div>

<form method="get" action="${ctx}/admin/results" class="toolbar" aria-label="Filter results">
    <div class="field">
        <label class="form-label" for="gradeId">Grade</label>
        <select class="form-control" id="gradeId" name="gradeId">
            <option value="">All grades</option>
            <c:forEach items="${grades}" var="grade"><option value="${grade.id}" ${selectedGradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/></option></c:forEach>
        </select>
    </div>
    <div class="field">
        <label class="form-label" for="subjectId">Subject</label>
        <select class="form-control" id="subjectId" name="subjectId">
            <option value="">All subjects</option>
            <c:forEach items="${subjects}" var="subject"><option value="${subject.id}" ${selectedSubjectId == subject.id ? 'selected' : ''}><c:out value="${subject.name}"/></option></c:forEach>
        </select>
    </div>
    <div class="field">
        <label class="form-label" for="examId">Exam</label>
        <select class="form-control" id="examId" name="examId">
            <option value="">All exams</option>
            <c:forEach items="${exams}" var="exam"><option value="${exam.id}" ${selectedExamId == exam.id ? 'selected' : ''}><c:out value="${exam.title}"/></option></c:forEach>
        </select>
    </div>
    <button class="btn btn-primary" type="submit">Apply filters</button>
    <a class="btn btn-secondary" href="${ctx}/admin/results?gradeId=${selectedGradeId}&amp;subjectId=${selectedSubjectId}&amp;examId=${selectedExamId}&amp;export=csv">Export CSV</a>
    <a class="btn btn-ghost" href="${ctx}/admin/results">Clear</a>
</form>

<div class="panel">
    <c:choose>
        <c:when test="${empty results}">
            <div class="empty-state">
                <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-target"/></svg></span>
                <h2>No attempts yet</h2>
                <p>Submitted exam attempts will appear here.</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="table-wrap">
                <table class="data-table">
                    <caption class="visually-hidden">Student results</caption>
                    <thead><tr><th scope="col">Student</th><th scope="col">Exam</th><th scope="col">Score</th><th scope="col">Status</th><th scope="col">Submitted</th></tr></thead>
                    <tbody>
                    <c:forEach items="${results}" var="result">
                        <tr>
                            <td data-label="Student"><c:out value="${result.studentName}"/><br><span><c:out value="${result.studentEmail}"/></span></td>
                            <td data-label="Exam"><c:out value="${result.examTitle}"/><br><span><c:out value="${result.gradeLabel}"/> · <c:out value="${result.subjectName}"/></span></td>
                            <td data-label="Score">${result.score} / ${result.maxMarks} (${result.percentage}%)</td>
                            <td data-label="Status">${result.passed ? 'Passed' : 'Not passed'} · Attempt ${result.attemptNo}</td>
                            <td data-label="Submitted"><fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy, HH:mm"/></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<c:if test="${totalPages > 1}">
    <nav class="toolbar" aria-label="Result pages">
        <c:if test="${currentPage > 1}"><a class="btn btn-secondary" href="${ctx}/admin/results?gradeId=${selectedGradeId}&amp;subjectId=${selectedSubjectId}&amp;examId=${selectedExamId}&amp;page=${currentPage - 1}">Previous</a></c:if>
        <span>Page ${currentPage} of ${totalPages}</span>
        <c:if test="${currentPage < totalPages}"><a class="btn btn-secondary" href="${ctx}/admin/results?gradeId=${selectedGradeId}&amp;subjectId=${selectedSubjectId}&amp;examId=${selectedExamId}&amp;page=${currentPage + 1}">Next</a></c:if>
    </nav>
</c:if>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
