<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Register" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="row justify-content-center">
    <div class="col-md-8 col-lg-6">
        <div class="card">
            <div class="card-body p-4">
                <h1 class="h3 mb-1">Create student account</h1>
                <p class="text-muted mb-4">Register to take the Java and OOP exam.</p>

                <form method="post" action="${ctx}/register">
                    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">

                    <div class="mb-3">
                        <label class="form-label" for="name">Full name</label>
                        <input class="form-control ${not empty errors.name ? 'is-invalid' : ''}" type="text"
                               id="name" name="name" value="${fn:escapeXml(requestScope.name)}"
                               autocomplete="name" maxlength="100" required
                               aria-describedby="name-error" aria-invalid="${not empty errors.name}">
                        <c:if test="${not empty errors.name}">
                            <div class="invalid-feedback" id="name-error"><c:out value="${errors.name}"/></div>
                        </c:if>
                    </div>

                    <div class="mb-3">
                        <label class="form-label" for="email">Email</label>
                        <input class="form-control ${not empty errors.email ? 'is-invalid' : ''}" type="email"
                               id="email" name="email" value="${fn:escapeXml(requestScope.email)}"
                               autocomplete="email" maxlength="150" required
                               aria-describedby="email-error" aria-invalid="${not empty errors.email}">
                        <c:if test="${not empty errors.email}">
                            <div class="invalid-feedback" id="email-error"><c:out value="${errors.email}"/></div>
                        </c:if>
                    </div>

                    <div class="mb-3">
                        <label class="form-label" for="password">Password</label>
                        <input class="form-control ${not empty errors.password ? 'is-invalid' : ''}" type="password"
                               id="password" name="password" autocomplete="new-password" minlength="8" required
                               aria-describedby="password-help password-error"
                               aria-invalid="${not empty errors.password}">
                        <div class="form-text" id="password-help">At least 8 characters.</div>
                        <c:if test="${not empty errors.password}">
                            <div class="invalid-feedback" id="password-error"><c:out value="${errors.password}"/></div>
                        </c:if>
                    </div>

                    <div class="mb-4">
                        <label class="form-label" for="confirmPassword">Confirm password</label>
                        <input class="form-control ${not empty errors.confirmPassword ? 'is-invalid' : ''}"
                               type="password" id="confirmPassword" name="confirmPassword"
                               autocomplete="new-password" minlength="8" required
                               aria-describedby="confirmPassword-error"
                               aria-invalid="${not empty errors.confirmPassword}">
                        <c:if test="${not empty errors.confirmPassword}">
                            <div class="invalid-feedback" id="confirmPassword-error">
                                <c:out value="${errors.confirmPassword}"/>
                            </div>
                        </c:if>
                    </div>

                    <button class="btn btn-primary w-100" type="submit">Create account</button>
                </form>

                <p class="text-center text-muted mt-4 mb-0">
                    Already registered? <a href="${ctx}/login">Sign in</a>
                </p>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
