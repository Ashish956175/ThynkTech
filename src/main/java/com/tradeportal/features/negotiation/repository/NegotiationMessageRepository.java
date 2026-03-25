package com.tradeportal.features.negotiation.repository;

import com.tradeportal.features.negotiation.entity.NegotiationMessage;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface NegotiationMessageRepository extends JpaRepository<NegotiationMessage, Long> {

    List<NegotiationMessage> findBySessionIdOrderBySentAtAsc(Long sessionId);
}
