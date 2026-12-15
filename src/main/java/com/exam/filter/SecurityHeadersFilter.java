package com.exam.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.jsp.jstl.core.Config;

import java.io.IOException;
import java.util.Locale;

public class SecurityHeadersFilter implements Filter {

    private static final String CSP = "default-src 'self'; base-uri 'self'; object-src 'none'; "
            + "frame-ancestors 'none'; form-action 'self'; img-src 'self' data:; "
            + "style-src 'self'; script-src 'self'; font-src 'self'; connect-src 'self'";

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        // Deterministic JSTL fmt locale (dates/numbers) even for header-less clients.
        Config.set(httpRequest, Config.FMT_LOCALE, Locale.ENGLISH);

        httpResponse.setHeader("Content-Security-Policy", CSP);
        httpResponse.setHeader("X-Content-Type-Options", "nosniff");
        httpResponse.setHeader("X-Frame-Options", "DENY");
        httpResponse.setHeader("X-XSS-Protection", "0");
        httpResponse.setHeader("Referrer-Policy", "same-origin");
        httpResponse.setHeader("Permissions-Policy", "camera=(), microphone=(), geolocation=()");
        httpResponse.setHeader("Cross-Origin-Opener-Policy", "same-origin");

        httpResponse.setHeader("Strict-Transport-Security", "max-age=31536000; includeSubDomains");

        String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());
        boolean asset = path.startsWith("/assets/") || path.startsWith("/webjars/")
                || path.equals("/favicon.ico");
        httpResponse.setHeader("Cache-Control", asset ? "public, max-age=3600, must-revalidate" : "no-store");

        chain.doFilter(request, response);
    }
}
