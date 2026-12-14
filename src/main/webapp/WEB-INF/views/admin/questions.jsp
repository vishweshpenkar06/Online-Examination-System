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
        <p class="page-lede">The exam uses every question in this list. Keep the wording clear and the correct answer unambiguous.</p>
    </div>
    <a class="btn btn-primary" href="${ctx}/admin/questions/new">
        <svg class="icon" aria-hidden="true"><use href="#i-plus"/></svg>
        Add question
    </a>
</div>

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
                        <th scope="col">Correct</th>
                        <th scope="col" class="cell-actions">Actions</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach items="${questions}" var="question">
                        <tr data-question-row>
                            <td data-label="Question">
                                <span class="question-text" data-question-text><c:out value="${question.questionText}"/></span>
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

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
