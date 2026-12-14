<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Login" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="row justify-content-center">
    <div class="col-md-7 col-lg-5">
        <jsp:include page="/WEB-INF/views/common/alerts.jsp"/>
        <div class="card">
            <div class="card-body p-4">
                <h1 class="h3 mb-1">Sign in</h1>
                <p class="text-muted mb-4">Use your ExamPortal account.</p>

                <form method="post" action="${ctx}/login">
                    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                    <div class="mb-3">
                        <label class="form-label" for="email">Email</label>
                        <input class="form-control" type="email" id="email" name="email"
                               value="${fn:escapeXml(requestScope.email)}" autocomplete="email"
                               maxlength="150" required>
                    </div>
                    <div class="mb-4">
                        <label class="form-label" for="password">Password</label>
                        <input class="form-control" type="password" id="password" name="password"
                               autocomplete="current-password" required>
                    </div>
                    <button class="btn btn-primary w-100" type="submit">Sign in</button>
                </form>

                <p class="text-center text-muted mt-4 mb-0">
                    New student? <a href="${ctx}/register">Create an account</a>
                </p>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
