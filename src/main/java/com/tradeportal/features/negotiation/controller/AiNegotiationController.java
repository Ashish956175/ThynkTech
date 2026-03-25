package com.tradeportal.features.negotiation.controller;

import com.tradeportal.features.negotiation.service.AiIntelligenceService;
import com.tradeportal.features.negotiation.service.GeminiService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/ai/negotiation")
@RequiredArgsConstructor
@lombok.extern.slf4j.Slf4j
public class AiNegotiationController {

    private final AiIntelligenceService aiIntelligenceService;
    private final GeminiService geminiService;

    /** Existing insights endpoint — unchanged */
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

    /**
     * NEW: AI message suggestion endpoint powered by Google Gemini 2.0 Flash.
     * Returns 3 ready-to-send messages tailored to the user's role.
     *
     * POST /api/v1/ai/negotiation/suggest
     * Body: { "role":"BUYER"|"SELLER", "productName":"...", "askingPrice":50000,
     * "currentOffer":45000, "chatHistory":["msg1","msg2"] }
     */
    @PostMapping("/suggest")
    public ResponseEntity<Map<String, Object>> getSuggestions(@RequestBody Map<String, Object> body) {
        String role = (String) body.getOrDefault("role", "BUYER");
        String productName = (String) body.getOrDefault("productName", "Industrial Product");
        double askingPrice = ((Number) body.getOrDefault("askingPrice", 100000)).doubleValue();
        Double currentOffer = body.get("currentOffer") != null
                ? ((Number) body.get("currentOffer")).doubleValue()
                : null;

        @SuppressWarnings("unchecked")
        List<String> chatHistory = (List<String>) body.getOrDefault("chatHistory", List.of());

        log.info("AI suggest request — role:{} product:{} asking:{} offer:{}", role, productName, askingPrice,
                currentOffer);

        List<String> suggestions = geminiService.getSuggestions(role, productName, askingPrice, currentOffer,
                chatHistory);
        return ResponseEntity.ok(Map.of("suggestions", suggestions, "role", role));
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
