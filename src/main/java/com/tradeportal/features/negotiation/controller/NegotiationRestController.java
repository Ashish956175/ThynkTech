package com.tradeportal.features.negotiation.controller;

import com.tradeportal.features.negotiation.entity.NegotiationMessage;
import com.tradeportal.features.negotiation.entity.NegotiationSession;
import com.tradeportal.features.negotiation.service.NegotiationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/negotiation")
@RequiredArgsConstructor
public class NegotiationRestController {

    private final NegotiationService negotiationService;

    /**
     * Buyer calls this when clicking "Negotiate" on a product.
     * Creates (or retrieves) a session and returns the sessionId.
     * Body: { buyerId, buyerEmail, sellerId, sellerEmail, productId, productName,
     * askingPrice }
     */
    @PostMapping("/sessions")
    public ResponseEntity<NegotiationSession> createSession(
            @RequestBody Map<String, Object> body) {

        Integer buyerId = (Integer) body.get("buyerId");
        String buyerEmail = (String) body.get("buyerEmail");
        Integer sellerId = (Integer) body.get("sellerId");
        String sellerEmail = (String) body.get("sellerEmail");
        Integer productId = (Integer) body.get("productId");
        String productName = (String) body.get("productName");
        double askingPrice = ((Number) body.getOrDefault("askingPrice", 0)).doubleValue();

        NegotiationSession session = negotiationService.createOrGetSession(
                buyerId, buyerEmail, sellerId, sellerEmail, productId, productName, askingPrice);

        return ResponseEntity.ok(session);
    }

    /**
     * Returns all sessions for the logged-in user (buyer inbox + seller inbox
     * combined).
     * The frontend can filter by role to show different sections.
     * Requires JWT — userId extracted from principal.
     * Fallback: accepts ?userId= query param.
     */
    @GetMapping("/sessions")
    public ResponseEntity<List<NegotiationSession>> getUserSessions(
            @RequestParam(required = false) Integer userId,
            Authentication auth) {

        Integer resolvedId = userId;
        // Try to extract from JWT principal if not passed explicitly
        if (resolvedId == null && auth != null && auth.getDetails() instanceof Map) {
            @SuppressWarnings("unchecked")
            Map<String, Object> details = (Map<String, Object>) auth.getDetails();
            Object id = details.get("id");
            if (id instanceof Number)
                resolvedId = ((Number) id).intValue();
        }

        if (resolvedId == null)
            return ResponseEntity.badRequest().build();
        return ResponseEntity.ok(negotiationService.getSessionsForUser(resolvedId));
    }

    /** Returns ordered message history for a session */
    @GetMapping("/sessions/{sessionId}/messages")
    public ResponseEntity<List<NegotiationMessage>> getHistory(
            @PathVariable Long sessionId) {
        return ResponseEntity.ok(negotiationService.getHistory(sessionId));
    }

    /** Get a single session by id */
    @GetMapping("/sessions/{sessionId}")
    public ResponseEntity<NegotiationSession> getSession(@PathVariable Long sessionId) {
        return ResponseEntity.ok(negotiationService.getSession(sessionId));
    }

    /**
     * Send a message to a session via REST (Polling fallback).
     * Body: { senderId, senderEmail, senderRole, content }
     */
    @PostMapping("/sessions/{sessionId}/messages")
    public ResponseEntity<NegotiationMessage> sendMessage(
            @PathVariable Long sessionId,
            @RequestBody Map<String, Object> body) {

        Integer senderId = (Integer) body.get("senderId");
        String senderEmail = (String) body.get("senderEmail");
        String senderRole = (String) body.get("senderRole");
        String content = (String) body.get("content");

        NegotiationMessage saved = negotiationService.saveMessage(
                sessionId, senderId, senderEmail, senderRole, content);

        return ResponseEntity.ok(saved);
    }

    @PatchMapping("/sessions/{id}/status")
    public ResponseEntity<NegotiationSession> updateStatus(
            @PathVariable Long id,
            @RequestParam String status) {
        NegotiationSession session = negotiationService.getSession(id);
        session.setStatus(status);
        return ResponseEntity.ok(negotiationService.saveSession(session));
    }
}
