<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Question bank" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Question bank</p>
        <h1 class="page-title">Every question, in one place.</h1>
        <p class="page-lede">Filter by grade and subject, then keep wording clear and the correct answer unambiguous.</p>
    </div>
    <a class="btn btn-primary" href="${ctx}/admin/questions/new">
        <svg class="icon" aria-hidden="true"><use href="#i-plus"/></svg>
        Add question
    </a>
</div>

<form method="get" action="${ctx}/admin/questions" class="toolbar" aria-label="Filter questions">
    <div class="field">
        <label class="form-label" for="grade-filter">Grade</label>
        <select class="form-control" id="grade-filter" name="gradeId">
            <option value="">All grades</option>
            <c:forEach items="${grades}" var="grade">
                <option value="${grade.id}" ${selectedGradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/></option>
            </c:forEach>
        </select>
    </div>
    <div class="field">
        <label class="form-label" for="subject-filter">Subject</label>
        <select class="form-control" id="subject-filter" name="subjectId">
            <option value="">All subjects</option>
            <c:forEach items="${subjects}" var="subject">
                <option value="${subject.id}" ${selectedSubjectId == subject.id ? 'selected' : ''}><c:out value="${subject.name}"/></option>
            </c:forEach>
        </select>
    </div>
    <div class="field">
        <label class="form-label" for="status-filter">Status</label>
        <select class="form-control" id="status-filter" name="status">
            <option value="">All statuses</option>
            <option value="DRAFT" ${selectedStatus == 'DRAFT' ? 'selected' : ''}>Draft</option>
            <option value="PUBLISHED" ${selectedStatus == 'PUBLISHED' ? 'selected' : ''}>Published</option>
            <option value="ARCHIVED" ${selectedStatus == 'ARCHIVED' ? 'selected' : ''}>Archived</option>
        </select>
    </div>
    <button class="btn btn-primary" type="submit">Apply filters</button>
    <a class="btn btn-ghost" href="${ctx}/admin/questions">Clear</a>
</form>

<c:choose>
    <c:when test="${empty questions}">
        <div class="panel">
            <div class="empty-state">
                <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-book"/></svg></span>
                <h2>No questions yet</h2>
                <p>The exam cannot start until the question bank has at least one question.</p>
                <a class="btn btn-primary" href="${ctx}/admin/questions/new">Add the first question</a>
            </div>
        </div>
    </c:when>
    <c:otherwise>
        <div class="toolbar">
            <label class="search-field" for="question-search">
                <svg class="icon" aria-hidden="true"><use href="#i-search"/></svg>
                <span class="visually-hidden">Search questions</span>
                <input type="search" id="question-search" placeholder="Search by question text" data-question-search autocomplete="off">
            </label>
            <button class="search-clear" type="button" data-search-clear hidden aria-label="Clear search">
                <svg class="icon" aria-hidden="true"><use href="#i-x"/></svg>
            </button>
            <p class="toolbar-count" data-question-count>${fn:length(questions)} questions</p>
        </div>

        <div class="panel">
            <div class="table-wrap">
                <table class="data-table">
                    <caption class="visually-hidden">Question bank</caption>
                    <thead>
                    <tr>
                        <th scope="col">Question</th>
                        <th scope="col">Catalogue</th>
                        <th scope="col">Correct</th>
                        <th scope="col" class="cell-actions">Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${questions}" var="question">
                        <tr data-question-row>
                            <td data-label="Question">
                                <span class="question-text" data-question-text><c:out value="${question.questionText}"/></span>
                                <span class="recent-copy"><c:out value="${question.difficulty}"/> · ${question.marks} mark${question.marks == 1 ? '' : 's'} · <c:out value="${question.status}"/></span>
                            </td>
                            <td data-label="Catalogue">
                                <c:out value="${not empty question.gradeLabel ? question.gradeLabel : 'Unassigned'}"/><br>
                                <c:out value="${not empty question.subjectName ? question.subjectName : 'No subject'}"/>
                                <c:if test="${not empty question.topicName}"> · <c:out value="${question.topicName}"/></c:if>
                            </td>
                            <td data-label="Correct">
                                <span class="answer-key">${question.correctOption}</span>
                            </td>
                            <td data-label="Actions" class="cell-actions">
                                <a class="icon-btn icon-btn--quiet" href="${ctx}/admin/questions/edit?id=${question.id}"
                                   aria-label="Edit question: ${fn:escapeXml(question.questionText)}" title="Edit question">
                                    <svg class="icon" aria-hidden="true"><use href="#i-pencil"/></svg>
                                </a>
                                <form method="post" action="${ctx}/admin/questions/delete" class="inline-form"
                                      data-confirm="This question will be removed from the bank and from future exams. This cannot be undone."
                                      data-confirm-title="Delete this question?"
                                      data-confirm-button="Delete question">
                                    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                                    <input type="hidden" name="id" value="${question.id}">
                                    <button class="icon-btn icon-btn--danger" type="submit"
                                            aria-label="Delete question: ${fn:escapeXml(question.questionText)}" title="Delete question">
                                        <svg class="icon" aria-hidden="true"><use href="#i-trash"/></svg>
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>
            <div class="empty-state empty-state--search" data-search-empty hidden>
                <span class="empty-icon" aria-hidden="true"><svg class="icon"><use href="#i-search"/></svg></span>
                <h2>No matching questions</h2>
                <p>Try a different word or clear the search to see every question.</p>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<c:if test="${totalPages > 1}">
    <nav class="toolbar" aria-label="Question pages">
        <c:if test="${currentPage > 1}"><a class="btn btn-secondary" href="${ctx}/admin/questions?gradeId=${selectedGradeId}&amp;subjectId=${selectedSubjectId}&amp;status=${selectedStatus}&amp;q=${fn:escapeXml(searchQuery)}&amp;page=${currentPage - 1}">Previous</a></c:if>
        <span>Page ${currentPage} of ${totalPages} · ${totalQuestions} questions</span>
        <c:if test="${currentPage < totalPages}"><a class="btn btn-secondary" href="${ctx}/admin/questions?gradeId=${selectedGradeId}&amp;subjectId=${selectedSubjectId}&amp;status=${selectedStatus}&amp;q=${fn:escapeXml(searchQuery)}&amp;page=${currentPage + 1}">Next</a></c:if>
    </nav>
</c:if>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
