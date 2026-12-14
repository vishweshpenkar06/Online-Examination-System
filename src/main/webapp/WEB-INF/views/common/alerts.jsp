<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:choose>
    <c:when test="${param.status == 'registered'}">
        <div class="alert alert-success" role="status">Registration successful. Please sign in.</div>
    </c:when>
    <c:when test="${param.status == 'logout'}">
        <div class="alert alert-info" role="status">You have been signed out.</div>
    </c:when>
    <c:when test="${param.status == 'created'}">
        <div class="alert alert-success" role="status">Question created.</div>
    </c:when>
    <c:when test="${param.status == 'updated'}">
        <div class="alert alert-success" role="status">Question updated.</div>
    </c:when>
    <c:when test="${param.status == 'deleted'}">
        <div class="alert alert-success" role="status">Question deleted.</div>
    </c:when>
    <c:when test="${param.status == 'noQuestions'}">
        <div class="alert alert-warning" role="status">The question bank is empty. An administrator must add questions first.</div>
    </c:when>
    <c:when test="${param.status == 'noResult'}">
        <div class="alert alert-warning" role="status">You have not completed the exam yet.</div>
    </c:when>
</c:choose>
<c:if test="${not empty requestScope.successMessage}">
    <div class="alert alert-success" role="status"><c:out value="${requestScope.successMessage}"/></div>
</c:if>
<c:if test="${not empty requestScope.errorMessage}">
    <div class="alert alert-danger" role="alert"><c:out value="${requestScope.errorMessage}"/></div>
</c:if>
