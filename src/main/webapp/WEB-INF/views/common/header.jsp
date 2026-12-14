<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" scope="request"/>
<c:set var="requestUri" value="${pageContext.request.requestURI}"/>
<c:set var="adminArea" value="${sessionScope.userRole == 'ADMIN' and fn:contains(requestUri, '/admin/')}" scope="request"/>
<c:set var="authPage" value="${fn:contains(requestUri, '/login') or fn:contains(requestUri, '/register')}" scope="request"/>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="description" content="Grade-wise and subject-wise online exams for Classes 1–12, with configurable papers and clear result reports.">
    <meta name="theme-color" content="#eef3ef">
    <title><c:out value="${empty requestScope.pageTitle ? 'ExamPortal' : requestScope.pageTitle}"/> | ExamPortal</title>
    <link rel="icon" href="${ctx}/assets/favicon.svg" type="image/svg+xml">
    <script src="${ctx}/assets/js/theme-init.js"></script>
    <link rel="preload" href="${ctx}/assets/fonts/inter-latin.woff2" as="font" type="font/woff2" crossorigin>
    <link rel="preload" href="${ctx}/assets/fonts/fraunces-latin.woff2" as="font" type="font/woff2" crossorigin>
    <link rel="stylesheet" href="${ctx}/webjars/bootstrap/5.3.8/css/bootstrap.min.css">
    <link rel="stylesheet" href="${ctx}/assets/css/base.css?v=6">
    <link rel="stylesheet" href="${ctx}/assets/css/pages.css?v=6">
    <link rel="stylesheet" href="${ctx}/assets/css/animations.css?v=1">
</head>
<body class="${adminArea ? 'is-admin' : ''} ${authPage ? 'is-auth' : ''}">
<jsp:include page="/WEB-INF/views/common/icons.jsp"/>
<a class="skip-link" href="#main">Skip to content</a>

<header class="site-header navbar navbar-expand-lg">
    <div class="page-width header-inner">
        <a class="brand" href="${ctx}/" aria-label="ExamPortal home">
            <span class="brand-mark" aria-hidden="true">E</span>
            <span class="brand-word">Exam<span>Portal</span></span>
        </a>

        <c:choose>
            <c:when test="${authPage}">
                <div class="header-tools header-tools--auth">
                    <div class="accent-picker" role="group" aria-label="Accent colour">
                        <button class="accent-swatch" type="button" data-accent-btn="emerald" aria-pressed="true" aria-label="Emerald accent" title="Emerald"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="ocean" aria-pressed="false" aria-label="Ocean accent" title="Ocean"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="violet" aria-pressed="false" aria-label="Violet accent" title="Violet"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="sunset" aria-pressed="false" aria-label="Sunset accent" title="Sunset"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="rose" aria-pressed="false" aria-label="Rose accent" title="Rose"></button>
                    </div>
                    <a class="text-link text-link--quiet" href="${ctx}/">
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-left"/></svg>
                        <span>Back to home</span>
                    </a>
                    <button class="icon-btn theme-toggle" type="button" data-theme-toggle
                            aria-label="Switch to dark theme" aria-pressed="false">
                        <svg class="icon icon-moon" aria-hidden="true"><use href="#i-moon"/></svg>
                        <svg class="icon icon-sun" aria-hidden="true"><use href="#i-sun"/></svg>
                    </button>
                </div>
            </c:when>
            <c:otherwise>
                <div class="header-tools">
                    <div class="accent-picker" role="group" aria-label="Accent colour">
                        <button class="accent-swatch" type="button" data-accent-btn="emerald" aria-pressed="true" aria-label="Emerald accent" title="Emerald"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="ocean" aria-pressed="false" aria-label="Ocean accent" title="Ocean"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="violet" aria-pressed="false" aria-label="Violet accent" title="Violet"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="sunset" aria-pressed="false" aria-label="Sunset accent" title="Sunset"></button>
                        <button class="accent-swatch" type="button" data-accent-btn="rose" aria-pressed="false" aria-label="Rose accent" title="Rose"></button>
                    </div>
                    <button class="icon-btn theme-toggle" type="button" data-theme-toggle
                            aria-label="Switch to dark theme" aria-pressed="false">
                        <svg class="icon icon-moon" aria-hidden="true"><use href="#i-moon"/></svg>
                        <svg class="icon icon-sun" aria-hidden="true"><use href="#i-sun"/></svg>
                    </button>
                    <button class="icon-btn nav-toggle" type="button" data-bs-toggle="collapse"
                            data-bs-target="#mainNav" aria-controls="mainNav" aria-expanded="false"
                            aria-label="Open navigation">
                        <svg class="icon" aria-hidden="true"><use href="#i-menu"/></svg>
                    </button>
                </div>

                <div class="header-nav-wrap">
                    <div class="collapse navbar-collapse site-nav" id="mainNav">
                        <ul class="nav-list">
                            <c:choose>
                                <c:when test="${not empty sessionScope.userRole}">
                                    <c:choose>
                                        <c:when test="${sessionScope.userRole == 'ADMIN'}">
                                            <li class="header-admin-only">
                                                <a class="nav-link ${fn:contains(requestUri, '/admin/dashboard') ? 'is-active' : ''}"
                                                   href="${ctx}/admin/dashboard"
                                                   aria-current="${fn:contains(requestUri, '/admin/dashboard') ? 'page' : 'false'}">Dashboard</a>
                                            </li>
                                            <li class="header-admin-only">
                                                <a class="nav-link ${fn:contains(requestUri, '/admin/questions') ? 'is-active' : ''}"
                                                   href="${ctx}/admin/questions"
                                                   aria-current="${fn:contains(requestUri, '/admin/questions') ? 'page' : 'false'}">Questions</a>
                                            </li>
                                            <li class="header-admin-only">
                                                <a class="nav-link ${fn:contains(requestUri, '/admin/exams') ? 'is-active' : ''}" href="${ctx}/admin/exams">Exams</a>
                                            </li>
                                            <li class="header-admin-only">
                                                <a class="nav-link ${fn:contains(requestUri, '/admin/taxonomy') ? 'is-active' : ''}" href="${ctx}/admin/taxonomy">Grades &amp; subjects</a>
                                            </li>
                                            <li class="header-admin-only">
                                                <a class="nav-link ${fn:contains(requestUri, '/admin/results') ? 'is-active' : ''}" href="${ctx}/admin/results">Results</a>
                                            </li>
                                        </c:when>
                                        <c:otherwise>
                                            <li>
                                                <a class="nav-link ${fn:contains(requestUri, '/student/') ? 'is-active' : ''}"
                                                   href="${ctx}/student/dashboard"
                                                   aria-current="${fn:contains(requestUri, '/student/') ? 'page' : 'false'}">Dashboard</a>
                                            </li>
                                        </c:otherwise>
                                    </c:choose>
                                    <li class="nav-user-item">
                                        <div class="nav-user">
                                            <span class="avatar" aria-hidden="true"><c:out value="${fn:substring(sessionScope.userName, 0, 1)}"/></span>
                                            <span class="nav-user-copy">
                                                <span class="nav-user-name"><c:out value="${sessionScope.userName}"/></span>
                                                <span class="nav-user-role">${sessionScope.userRole == 'ADMIN' ? 'Administrator' : 'Student'}</span>
                                            </span>
                                            <a class="icon-btn icon-btn--quiet" href="${ctx}/account/password" aria-label="Change password" title="Change password">
                                                <svg class="icon" aria-hidden="true"><use href="#i-lock"/></svg>
                                            </a>
                                            <form method="post" action="${ctx}/logout" class="logout-form">
                                                <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                                                <button class="icon-btn icon-btn--quiet" type="submit" aria-label="Sign out" title="Sign out">
                                                    <svg class="icon" aria-hidden="true"><use href="#i-logout"/></svg>
                                                </button>
                                            </form>
                                        </div>
                                    </li>
                                </c:when>
                                <c:otherwise>
                                    <li><a class="nav-link" href="${ctx}/login">Sign in</a></li>
                                    <li><a class="btn btn-primary btn-sm" href="${ctx}/register">Create account</a></li>
                                </c:otherwise>
                            </c:choose>
                        </ul>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</header>

<c:choose>
    <c:when test="${adminArea}">
        <div class="admin-shell page-width">
            <aside class="admin-sidebar" aria-label="Admin workspace">
                <div class="sidebar-sticky">
                    <p class="sidebar-label">Workspace</p>
                    <nav class="sidebar-nav">
                        <a class="sidebar-link ${fn:contains(requestUri, '/admin/dashboard') ? 'is-active' : ''}"
                           href="${ctx}/admin/dashboard"
                           aria-current="${fn:contains(requestUri, '/admin/dashboard') ? 'page' : 'false'}">
                            <svg class="icon" aria-hidden="true"><use href="#i-grid"/></svg>
                            <span>Dashboard</span>
                        </a>
                        <a class="sidebar-link ${fn:contains(requestUri, '/admin/questions') ? 'is-active' : ''}"
                           href="${ctx}/admin/questions"
                           aria-current="${fn:contains(requestUri, '/admin/questions') ? 'page' : 'false'}">
                            <svg class="icon" aria-hidden="true"><use href="#i-list"/></svg>
                            <span>Question bank</span>
                        </a>
                        <a class="sidebar-link ${fn:contains(requestUri, '/admin/exams') ? 'is-active' : ''}"
                           href="${ctx}/admin/exams"
                           aria-current="${fn:contains(requestUri, '/admin/exams') ? 'page' : 'false'}">
                            <svg class="icon" aria-hidden="true"><use href="#i-file"/></svg>
                            <span>Exam papers</span>
                        </a>
                        <a class="sidebar-link ${fn:contains(requestUri, '/admin/taxonomy') ? 'is-active' : ''}"
                           href="${ctx}/admin/taxonomy"
                           aria-current="${fn:contains(requestUri, '/admin/taxonomy') ? 'page' : 'false'}">
                            <svg class="icon" aria-hidden="true"><use href="#i-book"/></svg>
                            <span>Grades &amp; subjects</span>
                        </a>
                        <a class="sidebar-link ${fn:contains(requestUri, '/admin/results') ? 'is-active' : ''}"
                           href="${ctx}/admin/results"
                           aria-current="${fn:contains(requestUri, '/admin/results') ? 'page' : 'false'}">
                            <svg class="icon" aria-hidden="true"><use href="#i-target"/></svg>
                            <span>Results</span>
                        </a>
                        <a class="sidebar-link ${fn:contains(requestUri, '/admin/users') ? 'is-active' : ''}"
                           href="${ctx}/admin/users">
                            <svg class="icon" aria-hidden="true"><use href="#i-users"/></svg>
                            <span>Users</span>
                        </a>
                    </nav>
                    <a class="btn btn-primary sidebar-cta" href="${ctx}/admin/questions/new">
                        <svg class="icon" aria-hidden="true"><use href="#i-plus"/></svg>
                        <span>New question</span>
                    </a>
                    <div class="sidebar-rule" aria-hidden="true"></div>
                    <p class="sidebar-label">At a glance</p>
                    <div class="sidebar-note">
                        <span class="status-dot" aria-hidden="true"></span>
                        <div>
                            <strong>Grade-wise exam papers</strong>
                            <p>Questions feed published papers by class and subject.</p>
                        </div>
                    </div>
                    <a class="sidebar-home" href="${ctx}/">
                        <span>View public site</span>
                        <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                    </a>
                </div>
            </aside>
            <div class="admin-column">
                <main id="main" class="admin-main">
    </c:when>
    <c:otherwise>
        <main id="main" class="site-main">
    </c:otherwise>
</c:choose>
