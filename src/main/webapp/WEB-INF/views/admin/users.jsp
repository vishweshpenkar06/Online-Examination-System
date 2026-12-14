<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Users" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Administration</p>
        <h1 class="page-title">Users and classes.</h1>
        <p class="page-lede">Update a student's class when they move grades.</p>
    </div>
</div>

<div class="panel">
    <div class="table-wrap">
        <table class="data-table">
            <caption class="visually-hidden">Users</caption>
            <thead><tr><th scope="col">User</th><th scope="col">Role</th><th scope="col">Class</th><th scope="col">Update</th></tr></thead>
            <tbody>
            <c:forEach items="${users}" var="user">
                <tr>
                    <td data-label="User"><c:out value="${user.name}"/><br><span><c:out value="${user.email}"/></span></td>
                    <td data-label="Role">${user.role}</td>
                    <td data-label="Class"><c:out value="${not empty user.gradeLabel ? user.gradeLabel : 'Not set'}"/></td>
                    <td data-label="Update">
                        <form method="post" action="${ctx}/admin/users" class="inline-form">
                            <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                            <input type="hidden" name="id" value="${user.id}">
                            <label class="visually-hidden" for="grade-${user.id}">Class for <c:out value="${user.name}"/></label>
                            <select class="form-control" id="grade-${user.id}" name="gradeId">
                                <option value="">Not set</option>
                                <c:forEach items="${grades}" var="grade">
                                    <option value="${grade.id}" ${user.gradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/></option>
                                </c:forEach>
                            </select>
                            <button class="btn btn-secondary btn-sm" type="submit">Save</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
