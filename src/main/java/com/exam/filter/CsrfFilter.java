package com.exam.filter;

import com.exam.util.SessionKeys;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

public class CsrfFilter implements Filter {

    private static final SecureRandom RANDOM = new SecureRandom();
    private static final String PARAMETER = "csrfToken";

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        if (isStatic(httpRequest)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = httpRequest.getSession(false);
        if ("POST".equalsIgnoreCase(httpRequest.getMethod())) {
            String expected = session == null ? null : (String) session.getAttribute(SessionKeys.CSRF_TOKEN);
            String submitted = httpRequest.getParameter(PARAMETER);
            if (expected == null || submitted == null || !constantTimeEquals(submitted, expected)) {
                httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }
            httpRequest.setAttribute(PARAMETER, expected);
        } else {
            if (session == null) {
                session = httpRequest.getSession(true);
            }
            String token = (String) session.getAttribute(SessionKeys.CSRF_TOKEN);
            if (token == null) {
                token = generateToken();
                session.setAttribute(SessionKeys.CSRF_TOKEN, token);
            }
            httpRequest.setAttribute(PARAMETER, token);
        }

        chain.doFilter(request, response);
    }

    public static void regenerate(HttpServletRequest request) {
        HttpSession session = request.getSession(true);
        String token = generateTokenInternal();
        session.setAttribute(SessionKeys.CSRF_TOKEN, token);
        request.setAttribute(PARAMETER, token);
    }

    private static String generateTokenInternal() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private boolean isStatic(HttpServletRequest request) {
        String path = request.getRequestURI().substring(request.getContextPath().length());
        return path.startsWith("/assets/") || path.startsWith("/webjars/") || path.equals("/favicon.ico");
    }

    private String generateToken() {
        return generateTokenInternal();
    }

    private boolean constantTimeEquals(String left, String right) {
        return MessageDigest.isEqual(
                left.getBytes(StandardCharsets.UTF_8),
                right.getBytes(StandardCharsets.UTF_8));
    }
}
