<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="pageTitle" value="Student dashboard" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<h1 class="h3 mb-4">Student dashboard</h1>

<c:choose>
    <c:when test="${not empty result}">
        <div class="card hero-card mb-4">
            <div class="card-body p-4">
                <p class="text-uppercase text-muted small mb-2">Exam completed</p>
                <p class="display-5 fw-bold mb-1">${result.score} / ${result.total}</p>
                <p class="h5 text-primary mb-3">${result.percentage}%</p>
                <p class="text-muted mb-4">
                    Submitted <fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy, HH:mm"/>
                </p>
                <a class="btn btn-primary" href="${ctx}/student/result">View your result</a>
            </div>
        </div>
    </c:when>
    <c:when test="${questionCount == 0}">
        <div class="card hero-card mb-4">
            <div class="card-body p-4">
                <h2 class="h5">No exam available yet</h2>
                <p class="text-muted mb-0">An administrator must add questions before the exam can start.</p>
            </div>
        </div>
    </c:when>
    <c:otherwise>
        <div class="card hero-card mb-4">
            <div class="card-body p-4">
                <h2 class="h5 mb-3">Ready to take the exam?</h2>
                <p class="text-muted">
                    The exam has <strong>${questionCount}</strong> multiple-choice questions.
                    All questions appear on one page and there is no time limit.
                </p>
                <div class="alert alert-warning" role="note">
                    You can submit the exam only once. Review your answers before submitting.
                </div>
                <a class="btn btn-primary btn-lg" href="${ctx}/student/exam">Start exam</a>
            </div>
        </div>
    </c:otherwise>
</c:choose>

<div class="card">
    <div class="card-body p-4">
        <h2 class="h6 text-uppercase text-muted mb-3">How it works</h2>
        <ol class="mb-0">
            <li>Answer every question on the exam page.</li>
            <li>Submit your answers.</li>
            <li>Review your score and the correct answers.</li>
        </ol>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
