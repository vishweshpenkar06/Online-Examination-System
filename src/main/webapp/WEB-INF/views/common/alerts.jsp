<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:choose>
    <c:when test="${param.status == 'registered'}">
        <div class="notice notice--success" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
            <div class="notice-copy"><p>Registration successful. Please sign in.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'passwordChanged'}">
        <div class="notice notice--success" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
            <div class="notice-copy"><p>Password updated.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'logout'}">
        <div class="notice notice--info" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-info"/></svg>
            <div class="notice-copy"><p>You have been signed out.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'created'}">
        <div class="notice notice--success" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
            <div class="notice-copy"><p>Question created.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'updated'}">
        <div class="notice notice--success" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
            <div class="notice-copy"><p>Question updated.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'deleted'}">
        <div class="notice notice--success" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
            <div class="notice-copy"><p>Question deleted.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'noQuestions'}">
        <div class="notice notice--warning" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-alert"/></svg>
            <div class="notice-copy"><p>The question bank is empty. An administrator must add questions first.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'noResult'}">
        <div class="notice notice--warning" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-alert"/></svg>
            <div class="notice-copy"><p>You have not completed the exam yet.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'chooseExam'}">
        <div class="notice notice--info" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-info"/></svg>
            <div class="notice-copy"><p>Choose an exam from your class catalogue to begin.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'wrongGrade'}">
        <div class="notice notice--warning" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-alert"/></svg>
            <div class="notice-copy"><p>That exam is not available for your class.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'expired'}">
        <div class="notice notice--warning" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-alert"/></svg>
            <div class="notice-copy"><p>This attempt passed the exam time limit, so it was not submitted.</p></div>
        </div>
    </c:when>
    <c:when test="${param.status == 'noExam'}">
        <div class="notice notice--warning" role="status">
            <svg class="notice-icon" aria-hidden="true"><use href="#i-alert"/></svg>
            <div class="notice-copy"><p>That exam is not available right now.</p></div>
        </div>
    </c:when>
</c:choose>
<c:if test="${not empty requestScope.successMessage}">
    <div class="notice notice--success" role="status">
        <svg class="notice-icon" aria-hidden="true"><use href="#i-check-circle"/></svg>
        <div class="notice-copy"><p><c:out value="${requestScope.successMessage}"/></p></div>
    </div>
</c:if>
<c:if test="${not empty requestScope.errorMessage}">
    <div class="notice notice--danger" role="alert">
        <svg class="notice-icon" aria-hidden="true"><use href="#i-alert"/></svg>
        <div class="notice-copy"><p><c:out value="${requestScope.errorMessage}"/></p></div>
    </div>
</c:if>
