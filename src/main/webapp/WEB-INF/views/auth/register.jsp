<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Create account" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="auth-page page-width">
    <div class="auth-layout">
        <aside class="auth-brand" aria-label="About the exam">
            <div class="auth-brand-inner">
                <p class="eyebrow eyebrow--light">ExamPortal · Classes 1–12</p>
                <p class="auth-brand-title">Start with<br>a clear head.</p>
                <p class="auth-brand-copy">
                    Create your student account with your class, take a subject paper,
                    and see exactly how you did.
                </p>
                <ul class="auth-points">
                    <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Choose your class once</li>
                    <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Rules are shown before you begin</li>
                    <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Topic-wise feedback after submission</li>
                </ul>
                <p class="auth-brand-note">Your class. Your subject. Your attempt.</p>
                <img class="auth-art" src="${ctx}/assets/img/auth-illustration.svg" alt="" width="800" height="600">
            </div>
        </aside>

        <section class="auth-panel" aria-labelledby="register-title">
            <div class="auth-panel-inner">
                <p class="eyebrow">Student registration</p>
                <h1 class="auth-title" id="register-title">Create your account.</h1>
                <p class="auth-lede">A few details and you are ready to begin.</p>

                <jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

                <form method="post" action="${ctx}/register" class="auth-form">
                    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">

                    <div class="field">
                        <label class="form-label" for="name">Full name</label>
                        <input class="form-control ${not empty errors.name ? 'is-invalid' : ''}" type="text"
                               id="name" name="name" value="${fn:escapeXml(requestScope.name)}"
                               autocomplete="name" maxlength="100" required autofocus
                               aria-describedby="name-error" aria-invalid="${not empty errors.name}">
                        <c:if test="${not empty errors.name}">
                            <p class="field-error" id="name-error"><c:out value="${errors.name}"/></p>
                        </c:if>
                    </div>

                    <div class="field">
                        <label class="form-label" for="email">Email address</label>
                        <input class="form-control ${not empty errors.email ? 'is-invalid' : ''}" type="email"
                               id="email" name="email" value="${fn:escapeXml(requestScope.email)}"
                               autocomplete="email" maxlength="150" required
                               aria-describedby="email-error" aria-invalid="${not empty errors.email}">
                        <c:if test="${not empty errors.email}">
                            <p class="field-error" id="email-error"><c:out value="${errors.email}"/></p>
                        </c:if>
                    </div>

                    <div class="field">
                        <label class="form-label" for="gradeId">Class</label>
                        <select class="form-control ${not empty errors.gradeId ? 'is-invalid' : ''}" id="gradeId" name="gradeId" required
                                aria-describedby="gradeId-error" aria-invalid="${not empty errors.gradeId}">
                            <option value="">Choose your class</option>
                            <c:forEach items="${grades}" var="grade">
                                <option value="${grade.id}" ${requestScope.gradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/> · <c:out value="${grade.stage}"/></option>
                            </c:forEach>
                        </select>
                        <c:if test="${not empty errors.gradeId}">
                            <p class="field-error" id="gradeId-error"><c:out value="${errors.gradeId}"/></p>
                        </c:if>
                    </div>

                    <div class="field">
                        <label class="form-label" for="password">Password</label>
                        <div class="input-wrap">
                            <input class="form-control ${not empty errors.password ? 'is-invalid' : ''}" type="password"
                                   id="password" name="password" autocomplete="new-password" minlength="8" required
                                   data-password-strength="password-strength"
                                   aria-describedby="password-help password-error"
                                   aria-invalid="${not empty errors.password}">
                            <button class="input-action" type="button" data-password-toggle="password"
                                    aria-label="Show password" aria-pressed="false">
                                <svg class="icon" aria-hidden="true"><use href="#i-eye"/></svg>
                            </button>
                        </div>
                        <div class="strength" id="password-strength" data-score="0">
                            <div class="strength-bars" aria-hidden="true">
                                <span class="strength-bar"></span>
                                <span class="strength-bar"></span>
                                <span class="strength-bar"></span>
                                <span class="strength-bar"></span>
                            </div>
                            <p class="strength-label" id="password-help" data-strength-label>Use 8+ characters with a number or symbol.</p>
                        </div>
                        <c:if test="${not empty errors.password}">
                            <p class="field-error" id="password-error"><c:out value="${errors.password}"/></p>
                        </c:if>
                    </div>

                    <div class="field">
                        <label class="form-label" for="confirmPassword">Confirm password</label>
                        <div class="input-wrap">
                            <input class="form-control ${not empty errors.confirmPassword ? 'is-invalid' : ''}"
                                   type="password" id="confirmPassword" name="confirmPassword"
                                   autocomplete="new-password" minlength="8" required
                                   aria-describedby="confirmPassword-error"
                                   aria-invalid="${not empty errors.confirmPassword}">
                            <button class="input-action" type="button" data-password-toggle="confirmPassword"
                                    aria-label="Show password" aria-pressed="false">
                                <svg class="icon" aria-hidden="true"><use href="#i-eye"/></svg>
                            </button>
                        </div>
                        <c:if test="${not empty errors.confirmPassword}">
                            <p class="field-error" id="confirmPassword-error"><c:out value="${errors.confirmPassword}"/></p>
                        </c:if>
                    </div>

                    <button class="btn btn-primary btn-block" type="submit">
                        Create account
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                    </button>
                </form>

                <p class="auth-switch">Already registered? <a href="${ctx}/login">Sign in</a></p>
                <p class="auth-note">
                    <svg class="icon" aria-hidden="true"><use href="#i-lock"/></svg>
                    Your password is stored securely. Attempt limits are set by each exam.
                </p>
            </div>
        </section>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
