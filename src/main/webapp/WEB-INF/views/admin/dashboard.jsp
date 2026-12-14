<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Admin dashboard" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h1 class="h3 mb-1">Admin dashboard</h1>
        <p class="text-muted mb-0">Manage the question bank and monitor student activity.</p>
    </div>
    <a class="btn btn-primary" href="${ctx}/admin/questions/new">Add question</a>
</div>

<div class="row g-3">
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-body">
                <p class="text-uppercase text-muted small mb-2">Questions</p>
                <p class="display-5 fw-bold mb-3">${questionCount}</p>
                <a class="btn btn-outline-primary" href="${ctx}/admin/questions">Manage questions</a>
            </div>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card h-100">
            <div class="card-body">
                <p class="text-uppercase text-muted small mb-2">Registered students</p>
                <p class="display-5 fw-bold mb-3">${studentCount}</p>
                <p class="text-muted mb-0">Students can take the exam once.</p>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
