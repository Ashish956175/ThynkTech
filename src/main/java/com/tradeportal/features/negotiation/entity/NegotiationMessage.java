package com.tradeportal.features.negotiation.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "negotiation_messages")
public class NegotiationMessage {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long sessionId;

    private Integer senderId;
    private String senderEmail;
    private String senderRole; // BUYER or SELLER

    @Column(columnDefinition = "TEXT")
    private String content;

    @Builder.Default
    private LocalDateTime sentAt = LocalDateTime.now();
}
