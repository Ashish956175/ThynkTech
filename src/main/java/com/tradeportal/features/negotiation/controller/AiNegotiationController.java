package com.tradeportal.features.negotiation.controller;

import com.tradeportal.features.negotiation.service.AiIntelligenceService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/ai/negotiation")
@RequiredArgsConstructor
public class AiNegotiationController {

    private final AiIntelligenceService aiIntelligenceService;

    @GetMapping("/insights")
    public Map<String, Object> getNegotiationInsights(
            @RequestParam String product,
            @RequestParam String location,
            @RequestParam Double buyerOffer,
            @RequestParam Integer sellerId) {

        Map<String, Object> marketData = aiIntelligenceService.predictMarketPrice(product, location);
        double marketPrice = (double) marketData.get("marketPrice");

        Integer fraudScore = aiIntelligenceService.calculateFraudScore(sellerId);

        double probability = computeProbability(buyerOffer, marketPrice, fraudScore);
        String risk = (fraudScore > 70) ? "CRITICAL"
                : (probability < 0.4) ? "HIGH" : (probability < 0.7) ? "MEDIUM" : "LOW";
        double suggestedOffer = marketPrice * 0.98;

        return Map.of(
                "successProbability", probability,
                "riskLevel", risk,
                "suggestedOffer", suggestedOffer,
                "marketPrice", marketPrice,
                "sellerRiskScore", fraudScore,
                "rationale",
                String.format("Based on %s market trends and seller's %d behavioral score.", location, fraudScore));
    }

    @GetMapping("/fraud-score/{userId}")
    public ResponseEntity<Integer> getFraudScore(@PathVariable Integer userId) {
        return ResponseEntity.ok(aiIntelligenceService.calculateFraudScore(userId));
    }

    private double computeProbability(Double offer, Double market, Integer fraudScore) {
        double ratio = offer / market;
        double riskPenalty = (fraudScore > 50) ? (fraudScore - 50) / 100.0 : 0;
        return Math.min(0.99, Math.max(0.05, (ratio * 0.9) - riskPenalty));
    }
}
