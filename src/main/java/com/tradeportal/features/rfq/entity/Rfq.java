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
@Table(name = "rfqs")
public class Rfq {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne
    @JoinColumn(name = "buyer_id")
    private User buyer;

    private String productName;
    private String description;
    private Integer quantity;
    private String unit; // Added unit field
    private Double targetPrice;

    private String location;

    @Enumerated(EnumType.STRING)
    private RfqStatus status;

    private LocalDateTime deadline;
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        if (status == null) {
            status = RfqStatus.OPEN;
        }
    }

    public enum RfqStatus {
        OPEN,
        CLOSED,
        AWARDED
    }
}
