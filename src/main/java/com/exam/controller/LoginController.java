package com.exam.controller;

import com.exam.filter.CsrfFilter;
import com.exam.model.User;
import com.exam.service.AuthService;
import com.exam.util.SessionKeys;
import com.exam.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.logging.Logger;

@WebServlet("/login")
public class LoginController extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(LoginController.class.getName());
    private static final ConcurrentHashMap<String, long[]> LOGIN_ATTEMPTS = new ConcurrentHashMap<>();
    private static final int MAX_FAILED_ATTEMPTS = 5;
    private static final long LOCKOUT_MILLIS = 15 * 60_000L;
    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute(SessionKeys.USER_ID) != null) {
            redirectToDashboard(request, response, (String) session.getAttribute(SessionKeys.USER_ROLE));
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String attemptKey = request.getRemoteAddr() + "|" + ValidationUtil.normalizeEmail(email);
        if (isLockedOut(attemptKey)) {
            request.setAttribute("email", ValidationUtil.trim(email));
            request.setAttribute("errorMessage", "Too many sign-in attempts. Please wait a few minutes and try again.");
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
            return;
        }
        Optional<User> user = authService.login(email, password);

        if (user.isPresent()) {
            LOGIN_ATTEMPTS.remove(attemptKey);
            HttpSession session = request.getSession(true);
            request.changeSessionId();
            CsrfFilter.regenerate(request);
            session.setAttribute(SessionKeys.USER_ID, user.get().getId());
            session.setAttribute(SessionKeys.USER_NAME, user.get().getName());
            session.setAttribute(SessionKeys.USER_ROLE, user.get().getRole());
            session.setAttribute(SessionKeys.GRADE_ID, user.get().getGradeId());
            redirectToDashboard(request, response, user.get().getRole());
            return;
        }

        recordFailedAttempt(attemptKey);
        LOG.warning("Failed login for " + logSafe(email) + " from " + request.getRemoteAddr());
        request.setAttribute("email", ValidationUtil.trim(email));
        request.setAttribute("errorMessage", "Invalid email or password.");
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    private boolean isLockedOut(String key) {
        long[] state = LOGIN_ATTEMPTS.get(key);
        if (state == null) {
            return false;
        }
        long now = System.currentTimeMillis();
        if (now - state[1] > LOCKOUT_MILLIS) {
            LOGIN_ATTEMPTS.remove(key);
            return false;
        }
        return state[0] >= MAX_FAILED_ATTEMPTS;
    }

    private void recordFailedAttempt(String key) {
        long now = System.currentTimeMillis();
        LOGIN_ATTEMPTS.compute(key, (ignored, state) -> {
            if (state == null || now - state[1] > LOCKOUT_MILLIS) {
                return new long[] {1, now};
            }
            state[0] += 1;
            state[1] = now;
            return state;
        });
    }

    private void redirectToDashboard(HttpServletRequest request, HttpServletResponse response, String role)
            throws IOException {
        String target = "ADMIN".equals(role) ? "/admin/dashboard" : "/student/dashboard";
        response.sendRedirect(request.getContextPath() + target);
    }

    private String logSafe(String value) {
        if (value == null) {
            return "";
        }
        String clean = value.replace('\r', '_').replace('\n', '_');
        return clean.length() > 150 ? clean.substring(0, 150) : clean;
    }
}
