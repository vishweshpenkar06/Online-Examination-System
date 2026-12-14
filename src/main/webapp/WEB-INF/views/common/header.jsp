<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" scope="request"/>
<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${empty requestScope.pageTitle ? 'ExamPortal' : requestScope.pageTitle}"/> | ExamPortal</title>
    <link rel="icon" href="${ctx}/assets/favicon.svg" type="image/svg+xml">
    <link rel="stylesheet" href="${ctx}/webjars/bootstrap/5.3.8/css/bootstrap.min.css">
    <link rel="stylesheet" href="${ctx}/assets/css/style.css">
</head>
<body>
<a class="skip-link" href="#main">Skip to content</a>
<nav class="navbar navbar-expand-lg bg-white border-bottom">
    <div class="container">
        <a class="navbar-brand fw-semibold" href="${ctx}/">ExamPortal</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav"
                aria-controls="mainNav" aria-expanded="false" aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav ms-auto align-items-lg-center gap-lg-2">
                <c:choose>
                    <c:when test="${not empty sessionScope.userRole}">
                        <c:choose>
                            <c:when test="${sessionScope.userRole == 'ADMIN'}">
                                <li class="nav-item"><a class="nav-link" href="${ctx}/admin/dashboard">Dashboard</a></li>
                                <li class="nav-item"><a class="nav-link" href="${ctx}/admin/questions">Questions</a></li>
                            </c:when>
                            <c:otherwise>
                                <li class="nav-item"><a class="nav-link" href="${ctx}/student/dashboard">Dashboard</a></li>
                            </c:otherwise>
                        </c:choose>
                        <li class="nav-item">
                            <span class="navbar-text small">Signed in as <c:out value="${sessionScope.userName}"/></span>
                        </li>
                        <li class="nav-item">
                            <form method="post" action="${ctx}/logout" class="d-inline">
                                <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                                <button type="submit" class="btn btn-outline-secondary btn-sm">Log out</button>
                            </form>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li class="nav-item"><a class="nav-link" href="${ctx}/login">Login</a></li>
                        <li class="nav-item"><a class="btn btn-primary btn-sm mt-2 mt-lg-0" href="${ctx}/register">Register</a></li>
                    </c:otherwise>
                </c:choose>
            </ul>
        </div>
    </div>
</nav>
<main id="main" class="container py-4">
