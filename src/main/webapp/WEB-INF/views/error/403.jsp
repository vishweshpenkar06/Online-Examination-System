<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" scope="page"/>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Access denied | ExamPortal</title>
    <link rel="icon" href="${ctx}/assets/favicon.svg" type="image/svg+xml">
    <script src="${ctx}/assets/js/theme-init.js"></script>
    <link rel="preload" href="${ctx}/assets/fonts/inter-latin.woff2" as="font" type="font/woff2" crossorigin>
    <link rel="preload" href="${ctx}/assets/fonts/fraunces-latin.woff2" as="font" type="font/woff2" crossorigin>
    <link rel="stylesheet" href="${ctx}/assets/css/base.css?v=6">
    <link rel="stylesheet" href="${ctx}/assets/css/pages.css?v=6">
</head>
<body class="error-page">
<jsp:include page="/WEB-INF/views/common/icons.jsp"/>
<header class="error-header page-width">
    <a class="brand" href="${ctx}/" aria-label="ExamPortal home">
        <span class="brand-mark" aria-hidden="true">E</span>
        <span class="brand-word">Exam<span>Portal</span></span>
    </a>
    <button class="icon-btn theme-toggle" type="button" data-theme-toggle
            aria-label="Switch to dark theme" aria-pressed="false">
        <svg class="icon icon-moon" aria-hidden="true"><use href="#i-moon"/></svg>
        <svg class="icon icon-sun" aria-hidden="true"><use href="#i-sun"/></svg>
    </button>
</header>
<main class="error-main page-width">
    <div class="error-layout">
        <p class="error-code" aria-hidden="true">403</p>
        <div class="error-copy">
            <p class="eyebrow">Access denied</p>
            <h1 class="error-title">This page is off limits.</h1>
            <p class="error-lede">Your account does not have permission to open this page. If you followed a link from inside ExamPortal, return to your dashboard and try again.</p>
            <div class="error-actions">
                <a class="btn btn-primary" href="${ctx}/">
                    Back to home
                    <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                </a>
                <a class="text-link" href="${ctx}/login">Sign in with another account</a>
            </div>
        </div>
    </div>
</main>
<footer class="error-footer page-width">
    <p>ExamPortal · Grade-wise exams for Classes 1–12.</p>
</footer>
<script src="${ctx}/assets/js/app.js"></script>
</body>
</html>
