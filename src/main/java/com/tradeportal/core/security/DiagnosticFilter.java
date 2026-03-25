package com.tradeportal.core.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
@lombok.extern.slf4j.Slf4j
public class DiagnosticFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {

        String uri = request.getRequestURI();
        String method = request.getMethod();
        String authHeader = request.getHeader("Authorization");

        log.info("DIAGNOSTIC START: {} {}", method, uri);
        log.info("DIAGNOSTIC: Authorization Header present: {}", (authHeader != null && !authHeader.isEmpty()));

        try {
            filterChain.doFilter(request, response);
        } finally {
            Authentication auth = SecurityContextHolder.getContext().getAuthentication();
            log.info("DIAGNOSTIC END: {} {} - Status: {} - Auth: {}",
                    method, uri, response.getStatus(), (auth != null ? auth.getName() : "Anonymous"));
        }
    }
}
