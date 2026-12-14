<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="${requestScope.formTitle}" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="row justify-content-center">
    <div class="col-lg-8">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h1 class="h3 mb-0"><c:out value="${requestScope.formTitle}"/></h1>
            <a class="btn btn-outline-secondary btn-sm" href="${ctx}/admin/questions">Back to questions</a>
        </div>

        <div class="card">
            <div class="card-body p-4">
                <form method="post" action="${ctx}${requestScope.formAction}">
                    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">
                    <c:if test="${question.id > 0}">
                        <input type="hidden" name="id" value="${question.id}">
                    </c:if>

                    <div class="mb-3">
                        <label class="form-label" for="questionText">Question</label>
                        <textarea class="form-control ${not empty errors.questionText ? 'is-invalid' : ''}"
                                  id="questionText" name="questionText" rows="3" maxlength="1000" required
                                  aria-describedby="questionText-error"
                                  aria-invalid="${not empty errors.questionText}"><c:out value="${question.questionText}"/></textarea>
                        <c:if test="${not empty errors.questionText}">
                            <div class="invalid-feedback" id="questionText-error">
                                <c:out value="${errors.questionText}"/>
                            </div>
                        </c:if>
                    </div>

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label" for="optionA">Option A</label>
                            <input class="form-control ${not empty errors.optionA ? 'is-invalid' : ''}" type="text"
                                   id="optionA" name="optionA" value="${fn:escapeXml(question.optionA)}"
                                   maxlength="255" required aria-describedby="optionA-error"
                                   aria-invalid="${not empty errors.optionA}">
                            <c:if test="${not empty errors.optionA}">
                                <div class="invalid-feedback" id="optionA-error"><c:out value="${errors.optionA}"/></div>
                            </c:if>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label" for="optionB">Option B</label>
                            <input class="form-control ${not empty errors.optionB ? 'is-invalid' : ''}" type="text"
                                   id="optionB" name="optionB" value="${fn:escapeXml(question.optionB)}"
                                   maxlength="255" required aria-describedby="optionB-error"
                                   aria-invalid="${not empty errors.optionB}">
                            <c:if test="${not empty errors.optionB}">
                                <div class="invalid-feedback" id="optionB-error"><c:out value="${errors.optionB}"/></div>
                            </c:if>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label" for="optionC">Option C</label>
                            <input class="form-control ${not empty errors.optionC ? 'is-invalid' : ''}" type="text"
                                   id="optionC" name="optionC" value="${fn:escapeXml(question.optionC)}"
                                   maxlength="255" required aria-describedby="optionC-error"
                                   aria-invalid="${not empty errors.optionC}">
                            <c:if test="${not empty errors.optionC}">
                                <div class="invalid-feedback" id="optionC-error"><c:out value="${errors.optionC}"/></div>
                            </c:if>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label" for="optionD">Option D</label>
                            <input class="form-control ${not empty errors.optionD ? 'is-invalid' : ''}" type="text"
                                   id="optionD" name="optionD" value="${fn:escapeXml(question.optionD)}"
                                   maxlength="255" required aria-describedby="optionD-error"
                                   aria-invalid="${not empty errors.optionD}">
                            <c:if test="${not empty errors.optionD}">
                                <div class="invalid-feedback" id="optionD-error"><c:out value="${errors.optionD}"/></div>
                            </c:if>
                        </div>
                    </div>

                    <fieldset class="mt-4">
                        <legend class="form-label">Correct option</legend>
                        <div class="d-flex flex-wrap gap-4">
                            <div class="form-check">
                                <input class="form-check-input" type="radio" name="correctOption" id="correctA"
                                       value="A" ${question.correctOption == 'A' ? 'checked' : ''} required>
                                <label class="form-check-label" for="correctA">A</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="radio" name="correctOption" id="correctB"
                                       value="B" ${question.correctOption == 'B' ? 'checked' : ''} required>
                                <label class="form-check-label" for="correctB">B</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="radio" name="correctOption" id="correctC"
                                       value="C" ${question.correctOption == 'C' ? 'checked' : ''} required>
                                <label class="form-check-label" for="correctC">C</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="radio" name="correctOption" id="correctD"
                                       value="D" ${question.correctOption == 'D' ? 'checked' : ''} required>
                                <label class="form-check-label" for="correctD">D</label>
                            </div>
                        </div>
                        <c:if test="${not empty errors.correctOption}">
                            <div class="text-danger small mt-2"><c:out value="${errors.correctOption}"/></div>
                        </c:if>
                    </fieldset>

                    <div class="d-flex gap-2 mt-4">
                        <button class="btn btn-primary" type="submit">Save question</button>
                        <a class="btn btn-outline-secondary" href="${ctx}/admin/questions">Cancel</a>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
