<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="footerUri" value="${pageContext.request.requestURI}"/>
</main>
<c:choose>
    <c:when test="${adminArea}">
            <footer class="site-footer site-footer--admin">
                <div class="footer-inner">
                    <div class="footer-brand">
                        <span class="brand-mark brand-mark--small" aria-hidden="true">E</span>
                        <div>
                            <p class="footer-name">ExamPortal</p>
                            <p class="footer-copy">Grade-wise exams for Classes 1–12, with clear subject papers and result reports.</p>
                        </div>
                    </div>
                    <p class="footer-meta">Administrator workspace</p>
                </div>
            </footer>
            </div>
        </div>
    </c:when>
    <c:otherwise>
        <footer class="site-footer">
            <div class="page-width footer-inner">
                <div class="footer-brand">
                    <span class="brand-mark brand-mark--small" aria-hidden="true">E</span>
                    <div>
                        <p class="footer-name">ExamPortal</p>
                        <p class="footer-copy">Grade-wise exams for Classes 1–12, with clear subject papers and result reports.</p>
                    </div>
                </div>
                <p class="footer-meta">Grade-wise papers. Clear rules. A useful result report.</p>
            </div>
        </footer>
    </c:otherwise>
</c:choose>

<dialog class="confirm-dialog" id="confirm-dialog" aria-labelledby="confirm-title" aria-describedby="confirm-message">
    <div class="dialog-card">
        <span class="dialog-icon" aria-hidden="true">
            <svg class="icon" aria-hidden="true"><use href="#i-alert"/></svg>
        </span>
        <h2 class="dialog-title" id="confirm-title">Are you sure?</h2>
        <p class="dialog-copy" id="confirm-message">This action cannot be undone.</p>
        <div class="dialog-actions">
            <button class="btn btn-ghost" type="button" data-dialog-cancel>Cancel</button>
            <button class="btn btn-danger" type="button" data-dialog-confirm>Delete</button>
        </div>
    </div>
</dialog>

<script src="${pageContext.request.contextPath}/webjars/bootstrap/5.3.8/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js?v=6"></script>
<script src="${pageContext.request.contextPath}/assets/js/animations.js?v=2"></script>
<c:if test="${fn:contains(footerUri, '/admin/questions')}">
    <script src="${pageContext.request.contextPath}/assets/js/question-editor.js?v=6"></script>
</c:if>
<c:if test="${fn:contains(footerUri, '/student/exam')}">
    <script src="${pageContext.request.contextPath}/assets/js/exam.js?v=6"></script>
</c:if>
<c:if test="${fn:contains(footerUri, '/admin/taxonomy') or fn:contains(footerUri, '/admin/questions') or fn:contains(footerUri, '/admin/exams')}">
    <script src="${pageContext.request.contextPath}/assets/js/taxonomy.js?v=6"></script>
</c:if>
<c:if test="${fn:contains(footerUri, '/admin/exams')}">
    <script src="${pageContext.request.contextPath}/assets/js/exam-builder.js?v=6"></script>
</c:if>
</body>
</html>
