package com.tradeportal.features.rfq.entity;

import com.tradeportal.features.auth.entity.User;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "bids")
public class Bid {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "rfq_id")
    private Rfq rfq;

    @ManyToOne
    @JoinColumn(name = "seller_id")
    private User seller;

    private Double amount;
    private String terms;
    private Integer deliveryDays;
    private LocalDateTime createdAt;
}
