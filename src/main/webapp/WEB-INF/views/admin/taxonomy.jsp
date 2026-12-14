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
                    <form method="post" action="${ctx}/admin/taxonomy" class="auth-form">
                        <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                        <input type="hidden" name="action" value="subjectUpdate">
                        <input type="hidden" name="id" value="${subject.id}">
                        <div class="option-fields">
                            <div class="field"><label class="form-label" for="subject-name-${subject.id}">Name</label><input class="form-control" id="subject-name-${subject.id}" name="subjectName" value="${fn:escapeXml(subject.name)}" maxlength="80" required></div>
                            <div class="field"><label class="form-label" for="subject-slug-${subject.id}">Slug</label><input class="form-control" id="subject-slug-${subject.id}" name="slug" value="${fn:escapeXml(subject.slug)}" maxlength="80"></div>
                            <div class="field"><label class="form-label" for="subject-sort-${subject.id}">Sort order</label><input class="form-control" id="subject-sort-${subject.id}" name="sortOrder" type="number" min="0" step="1" value="${subject.sortOrder}"></div>
                            <div class="field"><label class="form-label" for="subject-accent-${subject.id}">Accent</label><input class="form-control" id="subject-accent-${subject.id}" name="accentColor" value="${fn:escapeXml(subject.accentColor)}" placeholder="#2447f0"></div>
                        </div>
                        <label class="correct-choice"><input type="checkbox" name="active" ${subject.active ? 'checked' : ''}><span class="choice-copy"><strong>Active</strong><span>${subject.active ? 'Available to assign' : 'Inactive'}</span></span></label>
                        <button class="btn btn-secondary btn-sm" type="submit">Save subject</button>
                    </form>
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
            <form method="get" action="${ctx}/admin/taxonomy" class="toolbar" aria-label="Filter topics">
                <div class="field"><label class="form-label" for="topicListGrade">Grade</label><select class="form-control" id="topicListGrade" name="gradeId"><c:forEach items="${grades}" var="grade"><option value="${grade.id}" ${selectedGradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/></option></c:forEach></select></div>
                <div class="field"><label class="form-label" for="topicListSubject">Subject</label><select class="form-control" id="topicListSubject" name="subjectId"><c:forEach items="${subjects}" var="subject"><option value="${subject.id}" ${selectedSubjectId == subject.id ? 'selected' : ''}><c:out value="${subject.name}"/></option></c:forEach></select></div>
                <button class="btn btn-secondary btn-sm" type="submit">View topics</button>
            </form>
            <c:if test="${not empty topics}">
                <ul class="recent-list">
                    <c:forEach items="${topics}" var="topic">
                        <li>
                            <form method="post" action="${ctx}/admin/taxonomy" class="inline-form">
                                <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                                <input type="hidden" name="action" value="topicUpdate">
                                <input type="hidden" name="id" value="${topic.id}">
                                <label class="visually-hidden" for="topic-edit-${topic.id}">Topic name</label>
                                <input class="form-control" id="topic-edit-${topic.id}" name="topicName" value="${fn:escapeXml(topic.name)}" maxlength="120" required>
                                <button class="btn btn-secondary btn-sm" type="submit">Save</button>
                            </form>
                            <form method="post" action="${ctx}/admin/taxonomy" class="inline-form" data-confirm="This topic will be removed. Questions using it will keep their text snapshots." data-confirm-title="Delete topic?" data-confirm-button="Delete topic">
                                <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                                <input type="hidden" name="action" value="topicDelete">
                                <input type="hidden" name="id" value="${topic.id}">
                                <button class="icon-btn icon-btn--danger" type="submit" aria-label="Delete topic ${fn:escapeXml(topic.name)}"><svg class="icon" aria-hidden="true"><use href="#i-trash"/></svg></button>
                            </form>
                        </li>
                    </c:forEach>
                </ul>
            </c:if>
        </div>
    </aside>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
