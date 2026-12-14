<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Grades and subjects" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>
<jsp:include page="/WEB-INF/views/common/alerts.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Catalogue</p>
        <h1 class="page-title">Grades, subjects and topics.</h1>
        <p class="page-lede">Classes 1–12 are seeded. Assign subjects to grades, then add topics used by questions and result reports.</p>
    </div>
</div>

<div class="admin-grid">
    <section class="panel" aria-labelledby="subjects-title">
        <div class="panel-head">
            <div>
                <p class="eyebrow">Subjects</p>
                <h2 class="panel-title" id="subjects-title">Subject catalogue</h2>
            </div>
        </div>

        <form method="post" action="${ctx}/admin/taxonomy" class="auth-form">
            <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
            <input type="hidden" name="action" value="subjectCreate">
            <div class="option-fields">
                <div class="field">
                    <label class="form-label" for="subjectName">Subject name</label>
                    <input class="form-control" id="subjectName" name="subjectName" maxlength="80" required>
                </div>
                <div class="field">
                    <label class="form-label" for="slug">Slug</label>
                    <input class="form-control" id="slug" name="slug" maxlength="80" placeholder="Generated from name if blank">
                </div>
                <div class="field">
                    <label class="form-label" for="accentColor">Accent colour</label>
                    <input class="form-control" id="accentColor" name="accentColor" placeholder="#2447f0">
                </div>
                <div class="field">
                    <label class="form-label" for="sortOrder">Sort order</label>
                    <input class="form-control" id="sortOrder" name="sortOrder" type="number" min="0" step="1" value="100">
                </div>
            </div>
            <label class="correct-choice">
                <input type="checkbox" name="active" checked>
                <span class="choice-key">On</span>
                <span class="choice-copy"><strong>Active</strong><span>Available to assign</span></span>
            </label>
            <button class="btn btn-primary" type="submit">Add subject</button>
        </form>

        <ul class="recent-list">
            <c:forEach items="${subjects}" var="subject">
                <li>
                    <div class="recent-copy">
                        <p><c:out value="${subject.name}"/> <span class="meta-chip"><c:out value="${subject.slug}"/></span></p>
                        <span>${subject.active ? 'Active' : 'Inactive'} · Order ${subject.sortOrder}</span>
                    </div>
                    <form method="post" action="${ctx}/admin/taxonomy" class="inline-form">
                        <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                        <input type="hidden" name="action" value="subjectToggle">
                        <input type="hidden" name="id" value="${subject.id}">
                        <button class="btn btn-ghost btn-sm" type="submit">${subject.active ? 'Deactivate' : 'Activate'}</button>
                    </form>
                </li>
            </c:forEach>
        </ul>
    </section>

    <aside class="panel panel--quiet" aria-labelledby="assign-title">
        <p class="eyebrow">Grade mapping</p>
        <h2 class="panel-title" id="assign-title">Assign a subject</h2>
        <form method="post" action="${ctx}/admin/taxonomy" class="auth-form">
            <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
            <input type="hidden" name="action" value="assignSubject">
            <div class="field">
                <label class="form-label" for="assignGrade">Grade</label>
                <select class="form-control" id="assignGrade" name="gradeId" required>
                    <c:forEach items="${grades}" var="grade"><option value="${grade.id}"><c:out value="${grade.label}"/></option></c:forEach>
                </select>
            </div>
            <div class="field">
                <label class="form-label" for="assignSubject">Subject</label>
                <select class="form-control" id="assignSubject" name="subjectId" required>
                    <c:forEach items="${subjects}" var="subject"><option value="${subject.id}"><c:out value="${subject.name}"/></option></c:forEach>
                </select>
            </div>
            <button class="btn btn-primary" type="submit">Assign subject</button>
        </form>

        <div class="field-group">
            <p class="field-group-title">Add a topic</p>
            <p class="field-group-hint">Topics belong to one grade and subject pair.</p>
            <form method="post" action="${ctx}/admin/taxonomy" class="auth-form">
                <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                <input type="hidden" name="action" value="topicCreate">
                <div class="field">
                    <label class="form-label" for="topicGrade">Grade</label>
                    <select class="form-control" id="topicGrade" name="gradeId" required>
                        <c:forEach items="${grades}" var="grade"><option value="${grade.id}" ${selectedGradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/></option></c:forEach>
                    </select>
                </div>
                <div class="field">
                    <label class="form-label" for="topicSubject">Subject</label>
                    <select class="form-control" id="topicSubject" name="subjectId" required>
                        <c:forEach items="${subjects}" var="subject"><option value="${subject.id}" ${selectedSubjectId == subject.id ? 'selected' : ''}><c:out value="${subject.name}"/></option></c:forEach>
                    </select>
                </div>
                <div class="field">
                    <label class="form-label" for="topicName">Topic name</label>
                    <input class="form-control" id="topicName" name="topicName" maxlength="120" required>
                </div>
                <button class="btn btn-secondary" type="submit">Add topic</button>
            </form>
            <c:if test="${not empty topics}">
                <ul class="check-list">
                    <c:forEach items="${topics}" var="topic"><li class="is-done"><svg class="icon" aria-hidden="true"><use href="#i-check-circle"/></svg><span><c:out value="${topic.name}"/></span></li></c:forEach>
                </ul>
            </c:if>
        </div>
    </aside>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
