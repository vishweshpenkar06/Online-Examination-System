<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Sign in" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="auth-page page-width">
    <div class="auth-layout">
        <aside class="auth-brand" aria-label="About the exam">
            <div class="auth-brand-inner">
                <p class="eyebrow eyebrow--light">ExamPortal · Classes 1–12</p>
                <p class="auth-brand-title">Good exams<br>feel simple.</p>
                <p class="auth-brand-copy">
                    A calm, focused place to show what you know in your class and subject,
                    with a result you can review properly.
                </p>
                <ul class="auth-points">
                    <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Grade-wise subject papers</li>
                    <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>One question at a time, at your pace</li>
                    <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Score, explanations, and topic feedback</li>
                </ul>
                <p class="auth-brand-note">Your class. Your subject. Your attempt.</p>
                <img class="auth-art" src="${ctx}/assets/img/auth-illustration.svg" alt="" width="800" height="600">
            </div>
        </aside>

        <section class="auth-panel" aria-labelledby="login-title">
            <div class="auth-panel-inner">
                <p class="eyebrow">Account access</p>
                <h1 class="auth-title" id="login-title">Welcome back.</h1>
                <p class="auth-lede">Sign in to continue to your exam dashboard.</p>

                <jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

                <form method="post" action="${ctx}/login" class="auth-form">
                    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                    <div class="field">
                        <label class="form-label" for="email">Email address</label>
                        <input class="form-control" type="email" id="email" name="email"
                               value="${fn:escapeXml(requestScope.email)}" autocomplete="email"
                               maxlength="150" required autofocus>
                    </div>
                    <div class="field">
                        <label class="form-label" for="password">Password</label>
                        <div class="input-wrap">
                            <input class="form-control" type="password" id="password" name="password"
                                   autocomplete="current-password" required>
                            <button class="input-action" type="button" data-password-toggle="password"
                                    aria-label="Show password" aria-pressed="false">
                                <svg class="icon" aria-hidden="true"><use href="#i-eye"/></svg>
                            </button>
                        </div>
                    </div>
                    <button class="btn btn-primary btn-block" type="submit">
                        Sign in
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                    </button>
                </form>

                <p class="auth-switch">New student? <a href="${ctx}/register">Create an account</a></p>
                <p class="auth-note">
                    <svg class="icon" aria-hidden="true"><use href="#i-shield"/></svg>
                    Administrators sign in with their administrator account.
                </p>
            </div>
        </section>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
