<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Focused online exams" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="home-page">
    <section class="home-hero page-width">
        <div class="hero-copy">
            <p class="eyebrow"><span class="eyebrow-dot" aria-hidden="true"></span>Online examination · Java &amp; OOP</p>
            <h1 class="hero-title">Prove what<br><span>you know.</span></h1>
            <p class="hero-lede">
                A focused online exam for Java and object-oriented programming.
                Ten questions, no time limit, and a clear answer review when you are done.
            </p>
            <div class="hero-actions">
                <c:choose>
                    <c:when test="${sessionScope.userRole == 'ADMIN'}">
                        <a class="btn btn-primary btn-lg" href="${ctx}/admin/dashboard">
                            Open admin dashboard
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                        </a>
                    </c:when>
                    <c:when test="${sessionScope.userRole == 'STUDENT'}">
                        <a class="btn btn-primary btn-lg" href="${ctx}/student/dashboard">
                            Open student dashboard
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a class="btn btn-primary btn-lg" href="${ctx}/register">
                            Start the exam
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                        </a>
                        <a class="text-link" href="${ctx}/login">I already have an account</a>
                    </c:otherwise>
                </c:choose>
            </div>
            <ul class="hero-facts">
                <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>10 questions</li>
                <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>No time limit</li>
                <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Instant score</li>
            </ul>
        </div>

        <div class="hero-visual" aria-hidden="true">
            <div class="preview-shadow" aria-hidden="true"></div>
            <figure class="exam-preview">
                <div class="preview-top">
                    <span class="preview-label">Sample question</span>
                    <span class="preview-count">03 / 10</span>
                </div>
                <div class="preview-progress"><span></span></div>
                <p class="preview-question">Which collection keeps the order in which items were added?</p>
                <ul class="preview-options">
                    <li class="is-selected"><span class="option-key">A</span>ArrayList</li>
                    <li><span class="option-key">B</span>HashSet</li>
                    <li><span class="option-key">C</span>TreeMap</li>
                    <li><span class="option-key">D</span>PriorityQueue</li>
                </ul>
                <div class="preview-footer">
                    <span>3 of 10 answered</span>
                    <span class="preview-next">Next <svg class="icon"><use href="#i-arrow-right"/></svg></span>
                </div>
            </figure>
            <div class="preview-result">
                <div class="score-ring score-ring--small" data-score-ring="80">
                    <span>8</span><small>/10</small>
                </div>
                <div>
                    <p class="preview-result-kicker">Sample result</p>
                    <p class="preview-result-copy">Instant scoring</p>
                </div>
            </div>
        </div>
    </section>

    <section class="home-section page-width" aria-labelledby="expect-title">
        <div class="section-intro">
            <p class="eyebrow">What to expect</p>
            <h2 class="section-title" id="expect-title">A quieter way to be assessed.</h2>
            <p class="section-lede">
                No timers, no hidden steps, and no guesswork about what happens next.
                The exam is designed to stay out of the way while you work.
            </p>
        </div>
        <div class="expect-grid">
            <article class="expect-item">
                <p class="expect-label">The exam</p>
                <h3>Ten focused questions.</h3>
                <p>Core Java and object-oriented concepts, one clear question at a time. Every question counts.</p>
            </article>
            <article class="expect-item">
                <p class="expect-label">The attempt</p>
                <h3>One honest attempt.</h3>
                <p>Take your time and review before you submit. Answers cannot be changed after the exam is submitted.</p>
            </article>
            <article class="expect-item">
                <p class="expect-label">The result</p>
                <h3>A result you can learn from.</h3>
                <p>See your score immediately, then review every answer beside the correct one.</p>
            </article>
        </div>
    </section>

    <section class="home-cta page-width" aria-labelledby="cta-title">
        <div class="cta-panel">
            <div class="cta-copy">
                <p class="eyebrow eyebrow--light">Ready when you are</p>
                <h2 class="cta-title" id="cta-title">One attempt.<br>A clear result.</h2>
                <p>Sign in, answer all ten questions, and get your score straight away.</p>
            </div>
            <div class="cta-actions">
                <c:choose>
                    <c:when test="${sessionScope.userRole == 'ADMIN'}">
                        <a class="btn btn-light btn-lg" href="${ctx}/admin/questions">
                            Review the question bank
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                        </a>
                    </c:when>
                    <c:when test="${sessionScope.userRole == 'STUDENT'}">
                        <a class="btn btn-light btn-lg" href="${ctx}/student/dashboard">
                            Go to your dashboard
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a class="btn btn-light btn-lg" href="${ctx}/register">
                            Create an account
                            <svg class="icon" aria-hidden="true"><use href="#i-arrow-right"/></svg>
                        </a>
                        <a class="cta-link" href="${ctx}/login">Already registered? Sign in</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </section>
</div>

<jsp:include page="/WEB-INF/views/common/footer.jsp"/>
