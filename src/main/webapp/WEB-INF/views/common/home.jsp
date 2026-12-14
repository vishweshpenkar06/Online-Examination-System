<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Home" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="row justify-content-center">
    <div class="col-lg-9">
        <section class="card hero-card border-0">
            <div class="card-body p-4 p-md-5">
                <span class="badge text-bg-primary mb-3">ExamPortal</span>
                <h1 class="display-5 fw-bold mb-3">Online Examination System</h1>
                <p class="lead text-muted mb-4">
                    A focused exam experience for Java and object-oriented programming.
                    Sign in to take the exam, or manage the question bank as an administrator.
                </p>
                <div class="d-flex flex-wrap gap-2">
                    <c:choose>
                        <c:when test="${sessionScope.userRole == 'ADMIN'}">
                            <a class="btn btn-primary" href="${ctx}/admin/dashboard">Open admin dashboard</a>
                        </c:when>
                        <c:when test="${sessionScope.userRole == 'STUDENT'}">
                            <a class="btn btn-primary" href="${ctx}/student/dashboard">Open student dashboard</a>
                        </c:when>
                        <c:otherwise>
                            <a class="btn btn-primary" href="${ctx}/login">Login</a>
                            <a class="btn btn-outline-primary" href="${ctx}/register">Create student account</a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </section>

        <div class="row g-3 mt-1">
            <div class="col-md-4">
                <div class="card h-100">
                    <div class="card-body">
                        <h2 class="h6 text-uppercase text-muted">Java and OOP</h2>
                        <p class="mb-0">Ten questions covering core Java and object-oriented concepts.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card h-100">
                    <div class="card-body">
                        <h2 class="h6 text-uppercase text-muted">Instant result</h2>
                        <p class="mb-0">Your score is calculated as soon as you submit the exam.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card h-100">
                    <div class="card-body">
                        <h2 class="h6 text-uppercase text-muted">Answer review</h2>
                        <p class="mb-0">See your answer and the correct answer for every question.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
