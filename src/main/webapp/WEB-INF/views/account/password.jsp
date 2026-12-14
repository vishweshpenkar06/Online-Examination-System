<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Change password" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="auth-page page-width">
    <section class="panel account-panel" aria-labelledby="password-title">
        <p class="eyebrow">Account security</p>
        <h1 class="panel-title" id="password-title">Change password</h1>
        <p class="panel-footnote">Use a new password you do not use elsewhere.</p>
        <form method="post" action="${ctx}/account/password" class="auth-form">
            <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
            <div class="field">
                <label class="form-label" for="currentPassword">Current password</label>
                <input class="form-control ${not empty errors.currentPassword ? 'is-invalid' : ''}" type="password" id="currentPassword" name="currentPassword" autocomplete="current-password" required>
                <c:if test="${not empty errors.currentPassword}"><p class="field-error"><c:out value="${errors.currentPassword}"/></p></c:if>
            </div>
            <div class="field">
                <label class="form-label" for="newPassword">New password</label>
                <div class="input-wrap">
                    <input class="form-control ${not empty errors.newPassword ? 'is-invalid' : ''}" type="password" id="newPassword" name="newPassword" autocomplete="new-password" minlength="8" required data-password-strength="password-strength">
                    <button class="input-action" type="button" data-password-toggle="newPassword" aria-label="Show password" aria-pressed="false"><svg class="icon" aria-hidden="true"><use href="#i-eye"/></svg></button>
                </div>
                <div class="strength" id="password-strength" data-score="0">
                    <div class="strength-bars" aria-hidden="true"><span class="strength-bar"></span><span class="strength-bar"></span><span class="strength-bar"></span><span class="strength-bar"></span></div>
                    <p class="strength-label" data-strength-label>Use 8+ characters with a number or symbol.</p>
                </div>
                <c:if test="${not empty errors.newPassword}"><p class="field-error"><c:out value="${errors.newPassword}"/></p></c:if>
            </div>
            <div class="field">
                <label class="form-label" for="confirmPassword">Confirm new password</label>
                <input class="form-control ${not empty errors.confirmPassword ? 'is-invalid' : ''}" type="password" id="confirmPassword" name="confirmPassword" autocomplete="new-password" minlength="8" required>
                <c:if test="${not empty errors.confirmPassword}"><p class="field-error"><c:out value="${errors.confirmPassword}"/></p></c:if>
            </div>
            <button class="btn btn-primary btn-block" type="submit">Update password</button>
        </form>
    </section>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
