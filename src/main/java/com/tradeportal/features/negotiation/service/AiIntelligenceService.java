package com.tradeportal.features.negotiation.service;

import org.springframework.stereotype.Service;
import java.util.Map;
import java.util.Random;

@Service
public class AiIntelligenceService {

    private final Random random = new Random();

    /**
     * Simulates market price prediction based on product and cluster location.
     */
    public Map<String, Object> predictMarketPrice(String product, String location) {
        // Mock data ranges for Pune clusters
        double basePrice = product.contains("CNC") ? 250000.0 : product.contains("Bolts") ? 85000.0 : 100000.0;

        // Add some "market volatility"
        double volatility = (random.nextDouble() * 0.1) - 0.05; // -5% to +5%
        double currentMarketPrice = basePrice * (1 + volatility);

        return Map.of(
                "product", product,
                "location", location,
                "marketPrice", currentMarketPrice,
                "confidenceScore", 0.92,
                "trend", volatility > 0 ? "UPWARD" : "STABLE");
    }

    /**
     * Calculates a behavioral fraud score for a user.
     */
    public Integer calculateFraudScore(Integer userId) {
        // For demo: IDs divisible by 7 are flagged as higher risk
        if (userId % 7 == 0) {
            return 85; // High risk
        }
        return 12 + random.nextInt(15); // Low risk baseline (12-27)
    }
}
