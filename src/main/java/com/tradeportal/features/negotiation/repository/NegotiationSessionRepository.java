package com.tradeportal.features.negotiation.repository;

import com.tradeportal.features.negotiation.entity.NegotiationSession;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.util.List;
import java.util.Optional;

public interface NegotiationSessionRepository extends JpaRepository<NegotiationSession, Long> {

    // Find session between the same buyer+seller+product (avoid duplicates)
    Optional<NegotiationSession> findByProductIdAndBuyerIdAndSellerId(
            Integer productId, Integer buyerId, Integer sellerId);

    // All sessions where user is buyer OR seller
    @Query("SELECT s FROM NegotiationSession s WHERE s.buyerId = :userId OR s.sellerId = :userId ORDER BY s.lastMessageAt DESC NULLS LAST")
    List<NegotiationSession> findByUserId(@Param("userId") Integer userId);
}
