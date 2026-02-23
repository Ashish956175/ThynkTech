package com.tradeportal.features.orders.entity;

import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.marketplace.entity.Product;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Date;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "orders")
public class Order {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne
    @JoinColumn(name = "buyer_id")
    private User buyer;

    @ManyToOne
    @JoinColumn(name = "seller_id")
    private User seller;

    @ManyToOne
    @JoinColumn(name = "product_id")
    private Product product;

    private Integer quantity;

    private Double totalAmount;

    @Enumerated(EnumType.STRING)
    private OrderStatus status;

    private Date createdAt;

    public enum OrderStatus {
        PENDING,
        NEGOTIATING,
        ESCROW_PENDING,
        PAID,
        SHIPPED,
        DELIVERED,
        COMPLETED
    }
}
