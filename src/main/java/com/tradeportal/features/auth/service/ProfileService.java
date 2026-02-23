package com.tradeportal.features.auth.service;

import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.auth.repository.UserRepository;
import com.tradeportal.shared.dto.UserProfileDTO;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
@lombok.extern.slf4j.Slf4j
public class ProfileService {

    private final UserRepository userRepository;

    public UserProfileDTO getCurrentProfile() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        final String finalEmail = (email != null) ? email.toLowerCase() : null;

        log.info("Fetching profile for user: {}", finalEmail);
        User user = userRepository.findByEmail(finalEmail)
                .orElseThrow(() -> {
                    log.error("User not found in database for email: {}", finalEmail);
                    return new RuntimeException("User not found");
                });

        var businessProfile = user.getBusinessProfile();
        log.info("User found: {}. Business profile present: {}", user.getEmail(), businessProfile != null);

        try {
            return UserProfileDTO.builder()
                    .email(user.getEmail())
                    .fullName(user.getFullName())
                    .phoneNumber(user.getPhoneNumber())
                    .businessName(businessProfile != null ? businessProfile.getBusinessName() : "N/A")
                    .gstNumber(businessProfile != null ? businessProfile.getGstNumber() : "N/A")
                    .panNumber(businessProfile != null ? businessProfile.getPanNumber() : "N/A")
                    .billingAddress(businessProfile != null ? businessProfile.getBillingAddress() : "N/A")
                    .shippingAddress(businessProfile != null ? businessProfile.getShippingAddress() : "N/A")
                    .location(businessProfile != null ? businessProfile.getLocation() : "Pune")
                    .trustScore(user.getTrustScore() != null ? user.getTrustScore() : 0)
                    .role(user.getRole() != null ? user.getRole().name() : "BUYER")
                    .subscriptionTier(user.getSubscriptionTier() != null ? user.getSubscriptionTier().name() : "FREE")
                    .verificationStatus(
                            user.getVerificationStatus() != null ? user.getVerificationStatus().name() : "PENDING")
                    .build();
        } catch (Exception e) {
            log.error("Error building UserProfileDTO for user {}: {}", email, e.getMessage());
            throw e;
        }
    }

    @Transactional
    public UserProfileDTO updateProfile(UserProfileDTO dto) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByEmail(email).orElseThrow();

        user.setFullName(dto.getFullName());
        user.setPhoneNumber(dto.getPhoneNumber());

        var businessProfile = user.getBusinessProfile();
        businessProfile.setBusinessName(dto.getBusinessName());
        businessProfile.setGstNumber(dto.getGstNumber());
        businessProfile.setPanNumber(dto.getPanNumber());
        businessProfile.setBillingAddress(dto.getBillingAddress());
        businessProfile.setShippingAddress(dto.getShippingAddress());
        businessProfile.setLocation(dto.getLocation());

        userRepository.save(user);
        return getCurrentProfile();
    }

    @Transactional
    public UserProfileDTO submitForVerification() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        User user = userRepository.findByEmail(email).orElseThrow();

        user.setVerificationStatus(User.VerificationStatus.PENDING);
        userRepository.save(user);
        return getCurrentProfile();
    }
}
