package com.tradeportal.features.auth.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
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
@Table(name = "business_profiles")
public class BusinessProfile {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    private String businessName;

    private String gstNumber;

    private boolean isGstVerified;

    private String panNumber;

    private boolean isPanVerified;

    private String billingAddress;

    private String shippingAddress;

    private String location; // Pune, Mumbai, etc.

    private Integer trustScore; // 0-100

    private Integer ethicalScore; // 0-100 (Sustainability, Fair Trade)

    private String sustainabilityRating; // GOLD, SILVER, BRONZE, NONE

    @JsonIgnore
    @OneToOne
    @JoinColumn(name = "user_id")
    private User user;
}
