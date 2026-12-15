<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Focused online exams" scope="request"/>
<jsp:include page="/WEB-INF/views/common/header.jsp"/>

<div class="home-page">
    <section class="home-hero page-width">
        <div class="hero-copy">
            <p class="eyebrow"><span class="eyebrow-dot" aria-hidden="true"></span>Classes 1–12 · Grade-wise exams</p>
            <h1 class="hero-title">Prove what<br><span>you know.</span></h1>
            <p class="hero-lede">
                Subject exams for every class, with clear instructions, a calm question-by-question runner,
                and a result report that shows what to revise next.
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
                <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Classes 1–12</li>
                <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Subject papers</li>
                <li><svg class="icon" aria-hidden="true"><use href="#i-check"/></svg>Topic-wise feedback</li>
            </ul>
            <ul class="hero-subjects" aria-label="Popular subjects">
                <li>Mathematics</li><li>English</li><li>Science</li><li>Social Science</li><li>Computer Science</li>
            </ul>
        </div>

        <div class="hero-visual" role="region" aria-label="Interactive sample question — try answering it">
            <div class="preview-shadow" aria-hidden="true"></div>
            <figure class="exam-preview">
                <div class="preview-top">
                    <span class="preview-label">Try a sample question</span>
                    <span class="preview-count" data-demo-count>01 / 04</span>
                </div>
                <div class="preview-progress"><span data-demo-progress></span></div>
                <p class="preview-question" data-demo-question>Which gas do plants take in for photosynthesis?</p>
                <ul class="preview-options">
                    <li><button class="preview-option" type="button" data-demo-option><span class="option-key">A</span><span data-demo-option-text>Oxygen</span></button></li>
                    <li><button class="preview-option" type="button" data-demo-option><span class="option-key">B</span><span data-demo-option-text>Carbon dioxide</span></button></li>
                    <li><button class="preview-option" type="button" data-demo-option><span class="option-key">C</span><span data-demo-option-text>Nitrogen</span></button></li>
                    <li><button class="preview-option" type="button" data-demo-option><span class="option-key">D</span><span data-demo-option-text>Hydrogen</span></button></li>
                </ul>
                <div class="preview-footer">
                    <span data-demo-answered>0 of 4 answered</span>
                    <button class="preview-next" type="button" data-demo-next disabled>Next <svg class="icon"><use href="#i-arrow-right"/></svg></button>
                </div>
            </figure>
            <div class="preview-result">
                <div class="score-ring score-ring--small" data-score-ring="80" role="meter" aria-valuemin="0" aria-valuemax="100" aria-valuenow="80" aria-label="Sample score 80 percent">
                    <span>8</span><small>/10</small>
                </div>
                <div>
                    <p class="preview-result-kicker">Sample result</p>
                    <p class="preview-result-copy">Instant scoring</p>
                </div>
            </div>
        </div>
    </section>

    <div class="hero-band page-width" data-reveal>
        <img class="hero-art" src="${ctx}/assets/img/hero-students.svg"
             alt="Illustration of students studying with a laptop quiz, books, a trophy and subject icons"
             width="1200" height="760">
    </div>

    <div class="subject-marquee page-width" aria-hidden="true">
        <div class="marquee-track">
            <div class="marquee-group">
                <span class="marquee-item">Mathematics</span><span class="marquee-star">✦</span>
                <span class="marquee-item">English</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Science</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Social Science</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Computer Science</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Hindi</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Physics</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Chemistry</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Biology</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Economics</span><span class="marquee-star">✦</span>
            </div>
            <div class="marquee-group">
                <span class="marquee-item">Mathematics</span><span class="marquee-star">✦</span>
                <span class="marquee-item">English</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Science</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Social Science</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Computer Science</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Hindi</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Physics</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Chemistry</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Biology</span><span class="marquee-star">✦</span>
                <span class="marquee-item">Economics</span><span class="marquee-star">✦</span>
            </div>
        </div>
    </div>

    <section class="home-section page-width" aria-labelledby="expect-title">
        <div class="section-intro" data-reveal>
            <p class="eyebrow">What to expect</p>
            <h2 class="section-title" id="expect-title">A quieter way to be assessed.</h2>
            <p class="section-lede">
                Instructions, marks, time, and attempts are shown before you begin.
                The runner stays out of the way while you work.
            </p>
        </div>
        <div class="expect-grid">
            <article class="expect-item" data-reveal data-tilt>
                <p class="expect-label">The exam</p>
                <h3>Papers for your class.</h3>
                <p>Mathematics, English, Science, Social Science, languages, and stream subjects for senior classes.</p>
            </article>
            <article class="expect-item" data-reveal data-tilt>
                <p class="expect-label">The attempt</p>
                <h3>Rules before you start.</h3>
                <p>Duration, attempts, pass mark, and negative marking are set by your teacher for each paper.</p>
            </article>
            <article class="expect-item" data-reveal data-tilt>
                <p class="expect-label">The result</p>
                <h3>A result you can learn from.</h3>
                <p>See your score immediately, then review every answer beside the correct one.</p>
            </article>
        </div>
    </section>

    <section class="subject-showcase page-width" aria-labelledby="subjects-title">
        <div class="section-intro" data-reveal>
            <p class="eyebrow">Subjects</p>
            <h2 class="section-title" id="subjects-title">One paper for every curiosity.</h2>
            <p class="section-lede">From fractions to functions, photosynthesis to Java — pick your class, pick your subject, and start.</p>
        </div>
        <div class="subject-grid">
            <article class="subject-tile" data-reveal data-tilt>
                <img src="${ctx}/assets/img/subject-maths.svg" alt="Mathematics illustration with pi and a calculator" width="480" height="300" loading="lazy">
                <h3>Mathematics</h3><p>Number sense, algebra, geometry and problem solving.</p>
            </article>
            <article class="subject-tile" data-reveal data-tilt>
                <img src="${ctx}/assets/img/subject-science.svg" alt="Science illustration with an atom and flask" width="480" height="300" loading="lazy">
                <h3>Science</h3><p>Experiments, concepts and how the world works.</p>
            </article>
            <article class="subject-tile" data-reveal data-tilt>
                <img src="${ctx}/assets/img/subject-english.svg" alt="English illustration with an open book" width="480" height="300" loading="lazy">
                <h3>English</h3><p>Reading, grammar, vocabulary and comprehension.</p>
            </article>
            <article class="subject-tile" data-reveal data-tilt>
                <img src="${ctx}/assets/img/subject-computer.svg" alt="Computer science illustration with a code window" width="480" height="300" loading="lazy">
                <h3>Computer Science</h3><p>Code, logic, OOP and how software thinks.</p>
            </article>
            <article class="subject-tile" data-reveal data-tilt>
                <img src="${ctx}/assets/img/subject-social.svg" alt="Social science illustration with a globe and columns" width="480" height="300" loading="lazy">
                <h3>Social Science</h3><p>History, geography, civics and maps.</p>
            </article>
            <article class="subject-tile" data-reveal data-tilt>
                <img src="${ctx}/assets/img/subject-languages.svg" alt="Languages illustration with speech bubbles" width="480" height="300" loading="lazy">
                <h3>Languages</h3><p>Hindi and more — scripts, words and sentences.</p>
            </article>
        </div>
    </section>

    <section class="home-cta page-width" aria-labelledby="cta-title">
        <div class="cta-panel" data-reveal>
            <img class="cta-art" src="${ctx}/assets/img/celebration.svg" alt="" width="600" height="420" loading="lazy">
            <div class="cta-copy">
                <p class="eyebrow eyebrow--light">Ready when you are</p>
                <h2 class="cta-title" id="cta-title">Your pace.<br>A clear result.</h2>
                <p>Register with your class, choose a subject paper, and get a clear score report.</p>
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
