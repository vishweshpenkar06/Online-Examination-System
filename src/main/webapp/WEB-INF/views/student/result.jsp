<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Result" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="card hero-card mb-4">
    <div class="card-body p-4 text-center">
        <p class="text-uppercase text-muted small mb-2">Your score</p>
        <p class="display-4 fw-bold mb-1">${result.score} / ${result.total}</p>
        <p class="h5 text-primary mb-3">${result.percentage}%</p>
        <p class="text-muted mb-0">
            Submitted <fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy, HH:mm"/>
        </p>
    </div>
</div>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
    <h2 class="h4 mb-0">Answer review</h2>
    <a class="btn btn-outline-secondary" href="${ctx}/student/dashboard">Back to dashboard</a>
</div>

<c:choose>
    <c:when test="${empty answers}">
        <div class="alert alert-warning" role="alert">No answers were recorded for this attempt.</div>
    </c:when>
    <c:otherwise>
        <c:forEach items="${answers}" var="answer">
            <div class="card question-card">
                <div class="card-body p-4">
                    <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
                        <h3 class="h6 mb-0">Question ${answer.questionNo}</h3>
                        <span class="badge ${answer.correct ? 'badge-correct' : 'badge-wrong'}">
                            ${answer.correct ? 'Correct' : 'Incorrect'}
                        </span>
                    </div>
                    <p class="mb-3"><c:out value="${answer.questionText}"/></p>

                    <dl class="row mb-0">
                        <dt class="col-sm-3">Your answer</dt>
                        <dd class="col-sm-9 ${answer.correct ? 'answer-correct' : 'answer-wrong'}">
                            <c:out value="${answer.selectedText}"/>
                        </dd>
                        <c:if test="${not answer.correct}">
                            <dt class="col-sm-3">Correct answer</dt>
                            <dd class="col-sm-9 answer-correct">
                                <c:out value="${answer.correctText}"/>
                            </dd>
                        </c:if>
                    </dl>
                </div>
            </div>
        </c:forEach>
    </c:otherwise>
</c:choose>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
