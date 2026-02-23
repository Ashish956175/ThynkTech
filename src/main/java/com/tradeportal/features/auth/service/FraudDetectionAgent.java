package com.tradeportal.features.auth.service;

import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.auth.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Random;

@Service
@RequiredArgsConstructor
public class FraudDetectionAgent {

    private final UserRepository userRepository;

    public int calculateTrustScore(Integer userId) {
        User user = userRepository.findById(userId).orElseThrow();
        
        // Simulated Agentic Logic
        int score = 50; // Base score
        
        if (user.getBusinessProfile().isGstVerified()) {
            score += 30;
        }
        
        if (user.getBusinessProfile().getLocation().equalsIgnoreCase("Pune")) {
            score += 10; // High trust for localized hub
        }

        // Random factor for simulation
        score += new Random().nextInt(10);
        
        return Math.min(score, 100);
    }

    public boolean simulateGstVerification(String gstNumber) {
        // Simple regex check simulation
        return gstNumber != null && gstNumber.matches("^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$");
    }
}
