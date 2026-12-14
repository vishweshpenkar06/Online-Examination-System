<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="${requestScope.formTitle}" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="page-head">
    <div class="page-head-copy">
        <p class="eyebrow">Question bank</p>
        <h1 class="page-title"><c:out value="${requestScope.formTitle}"/></h1>
        <p class="page-lede">Write one clear question, four distinct options, and mark the correct answer.</p>
    </div>
    <a class="text-link" href="${ctx}/admin/questions">
        <svg class="icon" aria-hidden="true"><use href="#i-arrow-left"/></svg>
        Back to question bank
    </a>
</div>

<form method="post" action="${ctx}${requestScope.formAction}" class="editor-layout" data-question-editor>
    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
    <c:if test="${question.id > 0}">
        <input type="hidden" name="id" value="${question.id}">
    </c:if>

    <div class="panel editor-panel">
        <div class="panel-head">
            <div>
                <p class="eyebrow">Question details</p>
                <h2 class="panel-title">What should students answer?</h2>
            </div>
        </div>

        <div class="field">
            <label class="form-label" for="questionText">Question</label>
            <textarea class="form-control ${not empty errors.questionText ? 'is-invalid' : ''}"
                      id="questionText" name="questionText" rows="4" maxlength="1000" required
                      placeholder="Write a single, focused question."
                      aria-describedby="questionText-error"
                      aria-invalid="${not empty errors.questionText}"><c:out value="${question.questionText}"/></textarea>
            <c:if test="${not empty errors.questionText}">
                <p class="field-error" id="questionText-error"><c:out value="${errors.questionText}"/></p>
            </c:if>
        </div>

        <div class="field-group">
            <p class="field-group-title">Grade, subject and topic</p>
            <p class="field-group-hint">Place this question in the catalogue so it can be used in grade-wise exam papers.</p>
            <div class="option-fields">
                <div class="field">
                    <label class="form-label" for="gradeId">Grade</label>
                    <select class="form-control" id="gradeId" name="gradeId">
                        <option value="">Not assigned</option>
                        <c:forEach items="${grades}" var="grade">
                            <option value="${grade.id}" ${question.gradeId == grade.id ? 'selected' : ''}><c:out value="${grade.label}"/></option>
                        </c:forEach>
                    </select>
                    <c:if test="${not empty errors.gradeId}"><p class="field-error"><c:out value="${errors.gradeId}"/></p></c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="subjectId">Subject</label>
                    <select class="form-control" id="subjectId" name="subjectId">
                        <option value="">Not assigned</option>
                        <c:forEach items="${subjectsForGrade}" var="subject">
                            <option value="${subject.id}" ${question.subjectId == subject.id ? 'selected' : ''}><c:out value="${subject.name}"/></option>
                        </c:forEach>
                    </select>
                    <c:if test="${not empty errors.subjectId}"><p class="field-error"><c:out value="${errors.subjectId}"/></p></c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="topicId">Topic</label>
                    <select class="form-control" id="topicId" name="topicId">
                        <option value="">No topic</option>
                        <c:forEach items="${topics}" var="topic">
                            <option value="${topic.id}" ${question.topicId == topic.id ? 'selected' : ''}><c:out value="${topic.name}"/></option>
                        </c:forEach>
                    </select>
                    <c:if test="${not empty errors.topicId}"><p class="field-error"><c:out value="${errors.topicId}"/></p></c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="difficulty">Difficulty</label>
                    <select class="form-control" id="difficulty" name="difficulty">
                        <option value="EASY" ${question.difficulty == 'EASY' ? 'selected' : ''}>Easy</option>
                        <option value="MEDIUM" ${empty question.difficulty or question.difficulty == 'MEDIUM' ? 'selected' : ''}>Medium</option>
                        <option value="HARD" ${question.difficulty == 'HARD' ? 'selected' : ''}>Hard</option>
                    </select>
                    <c:if test="${not empty errors.difficulty}"><p class="field-error"><c:out value="${errors.difficulty}"/></p></c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="marks">Marks</label>
                    <input class="form-control" type="number" id="marks" name="marks" min="1" max="100" step="1" value="${question.marks > 0 ? question.marks : 1}">
                    <c:if test="${not empty errors.marks}"><p class="field-error"><c:out value="${errors.marks}"/></p></c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="status">Status</label>
                    <select class="form-control" id="status" name="status">
                        <option value="DRAFT" ${question.status == 'DRAFT' ? 'selected' : ''}>Draft</option>
                        <option value="PUBLISHED" ${empty question.status or question.status == 'PUBLISHED' ? 'selected' : ''}>Published</option>
                        <option value="ARCHIVED" ${question.status == 'ARCHIVED' ? 'selected' : ''}>Archived</option>
                    </select>
                    <c:if test="${not empty errors.status}"><p class="field-error"><c:out value="${errors.status}"/></p></c:if>
                </div>
            </div>
        </div>

        <div class="field-group">
            <p class="field-group-title">Answer options</p>
            <p class="field-group-hint">Use four options that are clearly different from one another.</p>
            <div class="option-fields">
                <div class="field">
                    <label class="form-label" for="optionA">Option A</label>
                    <input class="form-control ${not empty errors.optionA ? 'is-invalid' : ''}" type="text"
                           id="optionA" name="optionA" value="${fn:escapeXml(question.optionA)}"
                           maxlength="255" required aria-describedby="optionA-error"
                           aria-invalid="${not empty errors.optionA}">
                    <c:if test="${not empty errors.optionA}">
                        <p class="field-error" id="optionA-error"><c:out value="${errors.optionA}"/></p>
                    </c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="optionB">Option B</label>
                    <input class="form-control ${not empty errors.optionB ? 'is-invalid' : ''}" type="text"
                           id="optionB" name="optionB" value="${fn:escapeXml(question.optionB)}"
                           maxlength="255" required aria-describedby="optionB-error"
                           aria-invalid="${not empty errors.optionB}">
                    <c:if test="${not empty errors.optionB}">
                        <p class="field-error" id="optionB-error"><c:out value="${errors.optionB}"/></p>
                    </c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="optionC">Option C</label>
                    <input class="form-control ${not empty errors.optionC ? 'is-invalid' : ''}" type="text"
                           id="optionC" name="optionC" value="${fn:escapeXml(question.optionC)}"
                           maxlength="255" required aria-describedby="optionC-error"
                           aria-invalid="${not empty errors.optionC}">
                    <c:if test="${not empty errors.optionC}">
                        <p class="field-error" id="optionC-error"><c:out value="${errors.optionC}"/></p>
                    </c:if>
                </div>
                <div class="field">
                    <label class="form-label" for="optionD">Option D</label>
                    <input class="form-control ${not empty errors.optionD ? 'is-invalid' : ''}" type="text"
                           id="optionD" name="optionD" value="${fn:escapeXml(question.optionD)}"
                           maxlength="255" required aria-describedby="optionD-error"
                           aria-invalid="${not empty errors.optionD}">
                    <c:if test="${not empty errors.optionD}">
                        <p class="field-error" id="optionD-error"><c:out value="${errors.optionD}"/></p>
                    </c:if>
                </div>
            </div>
        </div>

        <fieldset class="correct-fieldset">
            <legend class="field-group-title">Correct answer</legend>
            <p class="field-group-hint">Choose the one option that should be marked correct.</p>
            <div class="correct-grid">
                <label class="correct-choice">
                    <input type="radio" name="correctOption" value="A"
                           ${question.correctOption == 'A' ? 'checked' : ''} required>
                    <span class="choice-key">A</span>
                    <span class="choice-copy"><strong>Option A</strong><span>Mark as correct</span></span>
                    <svg class="icon choice-check" aria-hidden="true"><use href="#i-check-circle"/></svg>
                </label>
                <label class="correct-choice">
                    <input type="radio" name="correctOption" value="B"
                           ${question.correctOption == 'B' ? 'checked' : ''} required>
                    <span class="choice-key">B</span>
                    <span class="choice-copy"><strong>Option B</strong><span>Mark as correct</span></span>
                    <svg class="icon choice-check" aria-hidden="true"><use href="#i-check-circle"/></svg>
                </label>
                <label class="correct-choice">
                    <input type="radio" name="correctOption" value="C"
                           ${question.correctOption == 'C' ? 'checked' : ''} required>
                    <span class="choice-key">C</span>
                    <span class="choice-copy"><strong>Option C</strong><span>Mark as correct</span></span>
                    <svg class="icon choice-check" aria-hidden="true"><use href="#i-check-circle"/></svg>
                </label>
                <label class="correct-choice">
                    <input type="radio" name="correctOption" value="D"
                           ${question.correctOption == 'D' ? 'checked' : ''} required>
                    <span class="choice-key">D</span>
                    <span class="choice-copy"><strong>Option D</strong><span>Mark as correct</span></span>
                    <svg class="icon choice-check" aria-hidden="true"><use href="#i-check-circle"/></svg>
                </label>
            </div>
            <c:if test="${not empty errors.correctOption}">
                <p class="field-error"><c:out value="${errors.correctOption}"/></p>
            </c:if>
        </fieldset>

        <div class="field-group">
            <p class="field-group-title">Explanation</p>
            <p class="field-group-hint">Shown to students only after submission, never during the exam.</p>
            <div class="field">
                <label class="form-label" for="explanation">Explanation</label>
                <textarea class="form-control ${not empty errors.explanation ? 'is-invalid' : ''}" id="explanation" name="explanation" rows="3" maxlength="5000"
                          placeholder="Why is the correct answer right?"><c:out value="${question.explanation}"/></textarea>
                <c:if test="${not empty errors.explanation}"><p class="field-error"><c:out value="${errors.explanation}"/></p></c:if>
            </div>
        </div>

        <div class="form-actions">
            <button class="btn btn-primary" type="submit">
                <svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>
                Save question
            </button>
            <a class="btn btn-ghost" href="${ctx}/admin/questions">Cancel</a>
        </div>
    </div>

    <aside class="editor-preview" aria-label="Student preview">
        <div class="editor-preview-head">
            <div>
                <p class="eyebrow">Student preview</p>
                <h2 class="panel-title">How it will read.</h2>
            </div>
            <span class="live-badge"><span class="live-dot" aria-hidden="true"></span>Live</span>
        </div>
        <div class="editor-preview-card">
            <p class="preview-kicker">Question</p>
            <p class="preview-question-text is-placeholder" data-preview-question>Your question will appear here.</p>
            <ul class="preview-answer-list">
                <li data-preview-option="A">
                    <span class="option-key">A</span>
                    <span class="is-placeholder" data-preview-text>Option A</span>
                    <span class="preview-correct" data-preview-correct hidden>Correct</span>
                </li>
                <li data-preview-option="B">
                    <span class="option-key">B</span>
                    <span class="is-placeholder" data-preview-text>Option B</span>
                    <span class="preview-correct" data-preview-correct hidden>Correct</span>
                </li>
                <li data-preview-option="C">
                    <span class="option-key">C</span>
                    <span class="is-placeholder" data-preview-text>Option C</span>
                    <span class="preview-correct" data-preview-correct hidden>Correct</span>
                </li>
                <li data-preview-option="D">
                    <span class="option-key">D</span>
                    <span class="is-placeholder" data-preview-text>Option D</span>
                    <span class="preview-correct" data-preview-correct hidden>Correct</span>
                </li>
            </ul>
        </div>
        <p class="editor-preview-note">The correct answer is highlighted here for you only. Students do not see it during the exam.</p>
    </aside>
</form>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
