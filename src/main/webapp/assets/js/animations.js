/* Motion layer: scroll reveals, counters, 3D tilt, ripples, hero demo quiz,
   confetti. No-ops entirely under prefers-reduced-motion. */
(function () {
    "use strict";

    var reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduced) { return; }
    document.documentElement.classList.add("anim-ready");

    /* ---------------- confetti ---------------- */
    var canvas = null, parts = [], rafId = null;
    var COLORS = ["#166534", "#2ec4b6", "#ffb703", "#ef476f", "#4ea8de", "#e7c36a"];

    function confetti(x, y, count) {
        if (!canvas) {
            canvas = document.createElement("canvas");
            canvas.className = "confetti-canvas";
            canvas.setAttribute("aria-hidden", "true");
            document.body.appendChild(canvas);
        }
        canvas.width = window.innerWidth;
        canvas.height = window.innerHeight;
        var ctx = canvas.getContext("2d");
        for (var i = 0; i < count; i++) {
            var angle = Math.random() * Math.PI * 2;
            var speed = 4 + Math.random() * 8;
            parts.push({
                x: x, y: y,
                vx: Math.cos(angle) * speed,
                vy: Math.sin(angle) * speed - 6,
                size: 5 + Math.random() * 7,
                color: COLORS[Math.floor(Math.random() * COLORS.length)],
                rot: Math.random() * Math.PI,
                vr: (Math.random() - 0.5) * 0.3,
                life: 1
            });
        }
        if (rafId) { return; }
        (function tick() {
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            parts = parts.filter(function (p) { return p.life > 0 && p.y < canvas.height + 30; });
            parts.forEach(function (p) {
                p.vy += 0.28; p.x += p.vx; p.y += p.vy; p.vx *= 0.99; p.rot += p.vr; p.life -= 0.008;
                ctx.save();
                ctx.translate(p.x, p.y); ctx.rotate(p.rot);
                ctx.globalAlpha = Math.max(0, Math.min(1, p.life));
                ctx.fillStyle = p.color;
                ctx.fillRect(-p.size / 2, -p.size / 2, p.size, p.size * 0.62);
                ctx.restore();
            });
            if (parts.length) {
                rafId = window.requestAnimationFrame(tick);
            } else {
                rafId = null;
                ctx.clearRect(0, 0, canvas.width, canvas.height);
            }
        })();
    }

    /* ---------------- scroll reveals ---------------- */
    var revealEls = document.querySelectorAll("[data-reveal]");
    if ("IntersectionObserver" in window && revealEls.length) {
        var io = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) {
                    entry.target.classList.add("is-inview");
                    io.unobserve(entry.target);
                }
            });
        }, { threshold: 0.12, rootMargin: "0px 0px -40px 0px" });
        revealEls.forEach(function (el, i) {
            el.style.setProperty("--d", (i % 4) * 90 + "ms");
            io.observe(el);
        });
    } else {
        revealEls.forEach(function (el) { el.classList.add("is-inview"); });
    }

    /* ---------------- animated counters ---------------- */
    function animateCount(el) {
        var target = parseFloat(el.getAttribute("data-count"));
        if (isNaN(target)) { return; }
        var dur = 1100, start = null;
        function step(ts) {
            if (!start) { start = ts; }
            var t = Math.min(1, (ts - start) / dur);
            var eased = 1 - Math.pow(1 - t, 3);
            el.textContent = Math.round(target * eased).toLocaleString();
            if (t < 1) { window.requestAnimationFrame(step); }
        }
        window.requestAnimationFrame(step);
    }
    document.querySelectorAll(".stat-value").forEach(function (el) {
        if (!el.hasAttribute("data-count") && /^\d+$/.test(el.textContent.trim())) {
            el.setAttribute("data-count", el.textContent.trim());
        }
    });
    var counters = document.querySelectorAll("[data-count]");
    if ("IntersectionObserver" in window && counters.length) {
        var cio = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) {
                    animateCount(entry.target);
                    cio.unobserve(entry.target);
                }
            });
        }, { threshold: 0.4 });
        counters.forEach(function (el) { cio.observe(el); });
    }

    /* ---------------- 3D tilt ---------------- */
    if (window.matchMedia("(hover: hover) and (pointer: fine)").matches) {
        document.querySelectorAll("[data-tilt]").forEach(function (el) {
            var raf = null;
            el.addEventListener("pointermove", function (e) {
                if (raf) { return; }
                raf = window.requestAnimationFrame(function () {
                    var r = el.getBoundingClientRect();
                    var px = (e.clientX - r.left) / r.width - 0.5;
                    var py = (e.clientY - r.top) / r.height - 0.5;
                    el.style.setProperty("--mx", ((px + 0.5) * 100) + "%");
                    el.style.setProperty("--my", ((py + 0.5) * 100) + "%");
                    el.style.transform = "perspective(850px) rotateX(" + (-py * 8) + "deg) rotateY(" + (px * 10) + "deg) translateY(-4px) scale(1.015)";
                    raf = null;
                });
            });
            el.addEventListener("pointerleave", function () {
                el.style.transform = "";
            });
        });
    }

    /* ---------------- button ripple ---------------- */
    document.querySelectorAll(".btn").forEach(function (btn) {
        btn.addEventListener("click", function (e) {
            var r = btn.getBoundingClientRect();
            var size = Math.max(r.width, r.height);
            var ripple = document.createElement("span");
            ripple.className = "ripple";
            ripple.style.width = ripple.style.height = size + "px";
            ripple.style.left = (e.clientX - r.left - size / 2) + "px";
            ripple.style.top = (e.clientY - r.top - size / 2) + "px";
            btn.appendChild(ripple);
            window.setTimeout(function () { ripple.remove(); }, 650);
        });
    });

    /* ---------------- header shadow on scroll ---------------- */
    var header = document.querySelector(".site-header");
    if (header) {
        var onScroll = function () { header.classList.toggle("is-scrolled", window.scrollY > 8); };
        window.addEventListener("scroll", onScroll, { passive: true });
        onScroll();
    }

    /* ---------------- result celebration ---------------- */
    var celebrateEl = document.querySelector('[data-celebrate="true"]');
    if (celebrateEl) {
        window.setTimeout(function () {
            confetti(window.innerWidth * 0.3, window.innerHeight * 0.35, 80);
            confetti(window.innerWidth * 0.7, window.innerHeight * 0.35, 80);
        }, 450);
    }

    /* ---------------- hero demo quiz ---------------- */
    var preview = document.querySelector(".exam-preview");
    if (preview) {
        var QUESTIONS = [
            { q: "Which gas do plants take in for photosynthesis?",
              opts: ["Oxygen", "Carbon dioxide", "Nitrogen", "Hydrogen"], correct: 1 },
            { q: "What does JVM stand for?",
              opts: ["Java Verified Method", "Just Virtual Memory", "Java Virtual Machine", "Java Variable Manager"], correct: 2 },
            { q: "Which keyword is used to inherit a class in Java?",
              opts: ["implements", "extends", "inherits", "import"], correct: 1 },
            { q: "Which collection does not allow duplicate elements?",
              opts: ["ArrayList", "LinkedList", "Set", "Map"], correct: 2 }
        ];
        var qText = preview.querySelector("[data-demo-question]");
        var qCount = preview.querySelector("[data-demo-count]");
        var progress = preview.querySelector("[data-demo-progress]");
        var answeredEl = preview.querySelector("[data-demo-answered]");
        var nextBtn = preview.querySelector("[data-demo-next]");
        var optionBtns = Array.prototype.slice.call(preview.querySelectorAll("[data-demo-option]"));
        var resultRing = document.querySelector(".hero-visual .preview-result .score-ring");
        var idx = 0, score = 0, answered = false;

        function pad(n) { return (n < 10 ? "0" : "") + n; }

        function render() {
            var item = QUESTIONS[idx];
            answered = false;
            qText.textContent = item.q;
            qCount.textContent = pad(idx + 1) + " / " + pad(QUESTIONS.length);
            optionBtns.forEach(function (btn, i) {
                btn.disabled = false;
                btn.classList.remove("is-correct", "is-wrong");
                btn.closest("li").classList.remove("is-dim");
                btn.querySelector("[data-demo-option-text]").textContent = item.opts[i];
            });
            if (progress) { progress.style.width = (idx / QUESTIONS.length) * 100 + "%"; }
            if (answeredEl) { answeredEl.textContent = idx + " of " + QUESTIONS.length + " answered"; }
            nextBtn.disabled = true;
            nextBtn.firstChild.textContent = idx === QUESTIONS.length - 1 ? "See result " : "Next ";
        }

        function updateRing() {
            var pct = Math.round((score / QUESTIONS.length) * 100);
            if (resultRing) {
                resultRing.style.setProperty("--score", String(pct));
                resultRing.setAttribute("data-score-ring", String(pct));
                var num = resultRing.querySelector("span");
                if (num) { num.textContent = String(score); }
                var small = resultRing.querySelector("small");
                if (small) { small.textContent = "/" + QUESTIONS.length; }
            }
        }

        optionBtns.forEach(function (btn, i) {
            btn.addEventListener("click", function () {
                if (answered) { return; }
                answered = true;
                var item = QUESTIONS[idx];
                var right = i === item.correct;
                if (right) {
                    score++;
                    btn.classList.add("is-correct");
                    var r = btn.getBoundingClientRect();
                    confetti(r.left + r.width / 2, r.top + r.height / 2, 26);
                    if (resultRing) {
                        resultRing.classList.remove("ring-pop");
                        void resultRing.offsetWidth;
                        resultRing.classList.add("ring-pop");
                    }
                } else {
                    btn.classList.add("is-wrong");
                    optionBtns[item.correct].classList.add("is-correct");
                }
                optionBtns.forEach(function (b, j) {
                    b.disabled = true;
                    if (j !== i && j !== item.correct) { b.closest("li").classList.add("is-dim"); }
                });
                nextBtn.disabled = false;
                updateRing();
                if (progress) { progress.style.width = ((idx + 1) / QUESTIONS.length) * 100 + "%"; }
                if (answeredEl) { answeredEl.textContent = (idx + 1) + " of " + QUESTIONS.length + " answered"; }
            });
        });

        nextBtn.addEventListener("click", function () {
            if (idx < QUESTIONS.length - 1) {
                idx++;
                render();
            } else {
                preview.classList.add("is-done");
                qText.textContent = "Demo complete — you scored " + score + " of " + QUESTIONS.length +
                    ". Create an account to try a full paper!";
                if (answeredEl) { answeredEl.textContent = "Finished"; }
                nextBtn.firstChild.textContent = "Restart demo ";
                nextBtn.disabled = false;
                var r = preview.getBoundingClientRect();
                confetti(r.left + r.width / 2, r.top + r.height / 2, 90);
                nextBtn.onclick = function () {
                    preview.classList.remove("is-done");
                    idx = 0; score = 0;
                    updateRing();
                    render();
                    nextBtn.onclick = null;
                };
            }
        });

        render();
        updateRing();
    }

    /* ---------------- accent colour picker ---------------- */
    var accentBtns = document.querySelectorAll("[data-accent-btn]");
    function syncAccentButtons() {
        var current = document.documentElement.getAttribute("data-accent") || "emerald";
        accentBtns.forEach(function (b) {
            b.setAttribute("aria-pressed", String(b.getAttribute("data-accent-btn") === current));
        });
    }
    accentBtns.forEach(function (btn) {
        btn.addEventListener("click", function () {
            var name = btn.getAttribute("data-accent-btn");
            var rootEl = document.documentElement;
            rootEl.classList.add("accent-switching");
            rootEl.setAttribute("data-accent", name);
            try { window.localStorage.setItem("exam-accent", name); } catch (e) { /* private mode */ }
            syncAccentButtons();
            window.setTimeout(function () { rootEl.classList.remove("accent-switching"); }, 650);
        });
    });
    syncAccentButtons();

    /* ---------------- scroll progress + back-to-top ---------------- */
    var progressBar = document.createElement("div");
    progressBar.className = "scroll-progress";
    progressBar.setAttribute("aria-hidden", "true");
    document.body.appendChild(progressBar);

    var toTop = document.createElement("button");
    toTop.type = "button";
    toTop.className = "to-top";
    toTop.setAttribute("aria-label", "Back to top");
    toTop.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M12 19V5M5 12l7-7 7 7"/></svg>';
    document.body.appendChild(toTop);
    toTop.addEventListener("click", function () {
        window.scrollTo({ top: 0, behavior: "smooth" });
    });

    function onScrollProgress() {
        var max = document.documentElement.scrollHeight - window.innerHeight;
        var pct = max > 0 ? (window.scrollY / max) * 100 : 0;
        progressBar.style.width = pct + "%";
        toTop.classList.toggle("is-visible", window.scrollY > 600);
    }
    window.addEventListener("scroll", onScrollProgress, { passive: true });
    onScrollProgress();

    /* ---------------- hero cursor glow ---------------- */
    var hero = document.querySelector(".home-hero");
    if (hero && window.matchMedia("(hover: hover) and (pointer: fine)").matches) {
        var glow = document.createElement("div");
        glow.className = "cursor-glow";
        glow.setAttribute("aria-hidden", "true");
        hero.appendChild(glow);
        var gx = 0, gy = 0, tx = 0, ty = 0, glowRaf = null;
        function glowLoop() {
            gx += (tx - gx) * 0.12;
            gy += (ty - gy) * 0.12;
            glow.style.left = gx + "px";
            glow.style.top = gy + "px";
            if (Math.abs(tx - gx) > 0.5 || Math.abs(ty - gy) > 0.5) {
                glowRaf = window.requestAnimationFrame(glowLoop);
            } else {
                glowRaf = null;
            }
        }
        hero.addEventListener("pointermove", function (e) {
            var r = hero.getBoundingClientRect();
            tx = e.clientX - r.left;
            ty = e.clientY - r.top;
            if (!glowRaf) { glowRaf = window.requestAnimationFrame(glowLoop); }
        });
    }

    /* ---------------- exam timer urgency ---------------- */
    var timerChip = document.querySelector("[data-exam-timer]");
    var timerLabel = document.querySelector("[data-exam-timer-label]");
    if (timerChip && timerLabel) {
        window.setInterval(function () {
            var m = /(\d+):(\d{2})/.exec(timerLabel.textContent || "");
            if (m && (parseInt(m[1], 10) * 60 + parseInt(m[2], 10)) <= 120) {
                timerChip.classList.add("is-urgent");
            }
        }, 1000);
    }

    /* ---------------- page-wipe navigation ---------------- */
    var wipe = document.createElement("div");
    wipe.className = "page-wipe";
    wipe.setAttribute("aria-hidden", "true");
    document.body.appendChild(wipe);
    document.addEventListener("click", function (e) {
        if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) { return; }
        var a = e.target.closest ? e.target.closest("a[href]") : null;
        if (!a || a.target === "_blank") { return; }
        var href = a.getAttribute("href");
        if (!href || href.charAt(0) === "#") { return; }
        var url;
        try { url = new URL(a.href, window.location.href); } catch (err) { return; }
        if (url.origin !== window.location.origin) { return; }
        if (url.pathname === window.location.pathname && url.hash) { return; }
        e.preventDefault();
        document.documentElement.classList.add("is-navigating");
        window.setTimeout(function () { window.location.href = a.href; }, 260);
    });
    window.addEventListener("pageshow", function () {
        document.documentElement.classList.remove("is-navigating");
    });

    /* ---------------- result topic bars ---------------- */
    var topicBars = document.querySelectorAll(".topic-bar[data-pct]");
    if (topicBars.length && "IntersectionObserver" in window) {
        var tio = new IntersectionObserver(function (entries) {
            entries.forEach(function (entry) {
                if (entry.isIntersecting) {
                    var bar = entry.target;
                    bar.style.setProperty("--pct", bar.getAttribute("data-pct") + "%");
                    bar.classList.add("is-filled");
                    tio.unobserve(bar);
                }
            });
        }, { threshold: 0.4 });
        topicBars.forEach(function (bar) { tio.observe(bar); });
    } else {
        topicBars.forEach(function (bar) {
            bar.style.setProperty("--pct", bar.getAttribute("data-pct") + "%");
            bar.classList.add("is-filled");
        });
    }

    /* ---------------- exam keyboard shortcuts ---------------- */
    if (document.querySelector("[data-exam-form]")) {
        document.addEventListener("keydown", function (e) {
            var t = e.target;
            if (t && t.matches && t.matches('input[type="text"], input[type="email"], input[type="password"], textarea, select')) {
                return;
            }
            var step = document.querySelector(".exam-step.is-active") ||
                       document.querySelector("[data-question-step]:not([hidden])");
            if (!step) { return; }
            if (e.key >= "1" && e.key <= "4") {
                var radios = step.querySelectorAll('input[type="radio"]');
                var radio = radios[Number(e.key) - 1];
                if (radio) { radio.click(); }
            } else if (e.key === "ArrowRight") {
                var next = document.querySelector("[data-exam-next]");
                if (next && !next.hidden && !next.disabled) { next.click(); }
            } else if (e.key === "ArrowLeft") {
                var prev = document.querySelector("[data-exam-prev]");
                if (prev && !prev.disabled) { prev.click(); }
            } else if (e.key === "f" || e.key === "F") {
                var flag = step.querySelector("[data-exam-flag]");
                if (flag) { flag.click(); }
            }
        });
    }
})();
