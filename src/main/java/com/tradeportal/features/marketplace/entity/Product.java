package com.tradeportal.features.marketplace.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.tradeportal.features.auth.entity.User;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Entity
@Table(name = "products")
public class Product {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    private String name;

    private String description;

    private Double price;

    private Integer moq; // Minimum Order Quantity

    private String location; // Bhosari, Pimpri, Chakan, etc.

    private String deliveryEstimate;

    @JsonIgnore
    @ManyToOne
    @JoinColumn(name = "seller_id")
    private User seller;

    private String imageUrl;

    private boolean isVerified;
}
