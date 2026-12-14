<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Questions" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h1 class="h3 mb-1">Question bank</h1>
        <p class="text-muted mb-0">The exam uses every question in this list.</p>
    </div>
    <a class="btn btn-primary" href="${ctx}/admin/questions/new">Add question</a>
</div>

<div class="card">
    <div class="card-body p-0">
        <c:choose>
            <c:when test="${empty questions}">
                <div class="p-4 text-center">
                    <p class="mb-2">No questions yet.</p>
                    <a class="btn btn-primary" href="${ctx}/admin/questions/new">Add the first question</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <caption class="visually-hidden">Question bank</caption>
                        <thead>
                        <tr>
                            <th scope="col" class="ps-4">#</th>
                            <th scope="col">Question</th>
                            <th scope="col">Correct</th>
                            <th scope="col" class="text-end pe-4">Actions</th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach items="${questions}" var="question" varStatus="loop">
                            <tr>
                                <td class="ps-4 text-muted">${loop.count}</td>
                                <td>
                                    <span class="text-break"><c:out value="${question.questionText}"/></span>
                                </td>
                                <td><span class="badge text-bg-primary">${question.correctOption}</span></td>
                                <td class="text-end pe-4">
                                    <a class="btn btn-outline-secondary btn-sm"
                                       href="${ctx}/admin/questions/edit?id=${question.id}">Edit</a>
                                    <form method="post" action="${ctx}/admin/questions/delete"
                                          class="d-inline ms-1" data-confirm="Delete this question?">
                                        <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                                        <input type="hidden" name="id" value="${question.id}">
                                        <button class="btn btn-outline-danger btn-sm" type="submit">Delete</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
