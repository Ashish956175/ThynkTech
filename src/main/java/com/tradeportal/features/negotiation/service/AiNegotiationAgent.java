package com.tradeportal.features.negotiation.service;

import lombok.Data;
import org.springframework.stereotype.Service;

@Service
public class AiNegotiationAgent {

    @Data
    public static class NegotiationInsight {
        private double successProbability;
        private double suggestedCounterOffer;
        private String riskIndicator; // LOW, MEDIUM, HIGH
        private String recommendation;
    }

    public NegotiationInsight analyzeOffer(double currentPrice, double sellerAskingPrice, int quantity) {
        NegotiationInsight insight = new NegotiationInsight();

        double priceDiffRatio = (sellerAskingPrice - currentPrice) / sellerAskingPrice;

        // Simulated AI Logic
        if (priceDiffRatio < 0.1) {
            insight.setSuccessProbability(0.85);
            insight.setRiskIndicator("LOW");
            insight.setRecommendation("Great offer! High chance of acceptance.");
        } else if (priceDiffRatio < 0.25) {
            insight.setSuccessProbability(0.55);
            insight.setRiskIndicator("MEDIUM");
            insight.setRecommendation("Consider increasing offer by 5% to secure deal.");
        } else {
            insight.setSuccessProbability(0.20);
            insight.setRiskIndicator("HIGH");
            insight.setRecommendation("Offer too low for Bhosari industrial standards.");
        }

        insight.setSuggestedCounterOffer(sellerAskingPrice * (1 - (priceDiffRatio * 0.5)));

        return insight;
    }
}
