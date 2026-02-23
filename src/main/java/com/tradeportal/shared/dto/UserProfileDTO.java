package com.tradeportal.shared.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class UserProfileDTO {
    private String email;
    private String fullName;
    private String phoneNumber;
    private String businessName;
    private String gstNumber;
    private String panNumber;
    private String billingAddress;
    private String shippingAddress;
    private String location;
    private Integer trustScore;
    private String role;
    private String subscriptionTier;
    private String verificationStatus;
}
