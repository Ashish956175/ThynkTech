package com.tradeportal.features.negotiation.service;

import com.tradeportal.features.negotiation.entity.NegotiationMessage;
import com.tradeportal.features.negotiation.entity.NegotiationSession;
import com.tradeportal.features.negotiation.repository.NegotiationMessageRepository;
import com.tradeportal.features.negotiation.repository.NegotiationSessionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class NegotiationService {

    private final NegotiationSessionRepository sessionRepo;
    private final NegotiationMessageRepository messageRepo;

    /**
     * Buyer calls this when clicking "Negotiate" on a product.
     * Returns existing session if one already exists, otherwise creates a new one.
     */
    public NegotiationSession createOrGetSession(Integer buyerId, String buyerEmail,
            Integer sellerId, String sellerEmail,
            Integer productId, String productName,
            Double askingPrice) {
        return sessionRepo.findByProductIdAndBuyerIdAndSellerId(productId, buyerId, sellerId)
                .orElseGet(() -> sessionRepo.save(
                        NegotiationSession.builder()
                                .productId(productId)
                                .productName(productName)
                                .askingPrice(askingPrice)
                                .buyerId(buyerId)
                                .buyerEmail(buyerEmail)
                                .sellerId(sellerId)
                                .sellerEmail(sellerEmail)
                                .status("OPEN")
                                .createdAt(LocalDateTime.now())
                                .build()));
    }

    /** Persist a chat message and update session timestamp */
    public NegotiationMessage saveMessage(Long sessionId, Integer senderId,
            String senderEmail, String senderRole,
            String content) {
        // Update session's lastMessageAt
        sessionRepo.findById(sessionId).ifPresent(session -> {
            session.setLastMessageAt(LocalDateTime.now());
            sessionRepo.save(session);
        });

        return messageRepo.save(NegotiationMessage.builder()
                .sessionId(sessionId)
                .senderId(senderId)
                .senderEmail(senderEmail)
                .senderRole(senderRole)
                .content(content)
                .sentAt(LocalDateTime.now())
                .build());
    }

    /** Fetch ordered message history for a session */
    public List<NegotiationMessage> getHistory(Long sessionId) {
        return messageRepo.findBySessionIdOrderBySentAtAsc(sessionId);
    }

    /** All sessions where the user is buyer or seller (for the inbox screen) */
    public List<NegotiationSession> getSessionsForUser(Integer userId) {
        return sessionRepo.findByUserId(userId);
    }

    public NegotiationSession getSession(Long sessionId) {
        return sessionRepo.findById(sessionId).orElseThrow();
    }

    public NegotiationSession saveSession(NegotiationSession session) {
        return sessionRepo.save(session);
    }
}
