package com.tradeportal.features.negotiation.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "negotiation_sessions")
public class NegotiationSession {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Integer productId;
    private String productName;
    private Double askingPrice;

    private Integer buyerId;
    private String buyerEmail;

    private Integer sellerId;
    private String sellerEmail;

    @Builder.Default
    private String status = "OPEN"; // OPEN, CLOSED, ACCEPTED, REJECTED

    @Builder.Default
    private LocalDateTime createdAt = LocalDateTime.now();

    private LocalDateTime lastMessageAt;
}
