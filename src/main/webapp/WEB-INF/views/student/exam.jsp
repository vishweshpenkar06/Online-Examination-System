<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Exam" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
    <div>
        <h1 class="h3 mb-1">Exam</h1>
        <p class="text-muted mb-0">Select one answer for each question, then submit.</p>
    </div>
    <span class="badge text-bg-primary">${fn:length(questions)} questions</span>
</div>

<div class="alert alert-info" role="note">
    The exam can be submitted only once. Unanswered questions are marked incorrect.
</div>

<form method="post" action="${ctx}/student/exam/submit"
      data-confirm="Submit the exam? You cannot change your answers after this.">
    <input type="hidden" name="csrfToken" value="${requestScope.csrfToken}">

    <c:forEach items="${questions}" var="question" varStatus="loop">
        <div class="card question-card">
            <div class="card-body p-4">
                <fieldset>
                    <legend class="h5 mb-3">Question ${loop.count}</legend>
                    <p class="mb-3"><c:out value="${question.questionText}"/></p>

                    <div class="option-list">
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="q_${question.id}"
                                   id="q${question.id}A" value="A">
                            <label class="form-check-label" for="q${question.id}A">
                                <span class="fw-semibold">A.</span> <c:out value="${question.optionA}"/>
                            </label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="q_${question.id}"
                                   id="q${question.id}B" value="B">
                            <label class="form-check-label" for="q${question.id}B">
                                <span class="fw-semibold">B.</span> <c:out value="${question.optionB}"/>
                            </label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="q_${question.id}"
                                   id="q${question.id}C" value="C">
                            <label class="form-check-label" for="q${question.id}C">
                                <span class="fw-semibold">C.</span> <c:out value="${question.optionC}"/>
                            </label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="q_${question.id}"
                                   id="q${question.id}D" value="D">
                            <label class="form-check-label" for="q${question.id}D">
                                <span class="fw-semibold">D.</span> <c:out value="${question.optionD}"/>
                            </label>
                        </div>
                    </div>
                </fieldset>
            </div>
        </div>
    </c:forEach>

    <div class="d-flex gap-2 mt-4">
        <button class="btn btn-primary btn-lg" type="submit">Submit exam</button>
        <a class="btn btn-outline-secondary btn-lg" href="${ctx}/student/dashboard">Cancel</a>
    </div>
</form>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
