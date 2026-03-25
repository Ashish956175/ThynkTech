package com.tradeportal.features.negotiation.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.ArrayList;
import java.util.List;

/**
 * Proxies requests to Google Gemini 2.0 Flash (free tier).
 * Get your free API key at https://aistudio.google.com/app/apikey
 */
@Slf4j
@Service
public class GeminiService {

    @Value("${gemini.api.key}")
    private String apiKey;

    @Value("${gemini.model:gemini-2.0-flash}")
    private String model;

    private static final String GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent?key=%s";

    private final HttpClient httpClient = HttpClient.newHttpClient();
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * Generates 3 context-aware negotiation suggestions.
     *
     * @param role         "BUYER" or "SELLER"
     * @param productName  name of the product being negotiated
     * @param askingPrice  seller's listed price (₹)
     * @param currentOffer buyer's latest counter-offer (₹), null if first message
     * @param chatHistory  recent chat messages for context
     * @return list of 3 ready-to-send message suggestions
     */
    public List<String> getSuggestions(String role, String productName,
            double askingPrice, Double currentOffer,
            List<String> chatHistory) {

        String prompt = buildPrompt(role, productName, askingPrice, currentOffer, chatHistory);

        try {
            String requestBody = objectMapper.writeValueAsString(
                    java.util.Map.of("contents",
                            java.util.List.of(java.util.Map.of(
                                    "parts", java.util.List.of(
                                            java.util.Map.of("text", prompt))))));

            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(String.format(GEMINI_URL, model, apiKey)))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(requestBody))
                    .build();

            HttpResponse<String> response = httpClient.send(request,
                    HttpResponse.BodyHandlers.ofString());

            if (response.statusCode() == 200) {
                return parseGeminiResponse(response.body());
            } else {
                log.error("Gemini API error {}: {}", response.statusCode(), response.body());
                return getFallbackSuggestions(role, productName, askingPrice, currentOffer);
            }

        } catch (Exception e) {
            log.error("Failed to call Gemini API: {}", e.getMessage());
            return getFallbackSuggestions(role, productName, askingPrice, currentOffer);
        }
    }

    private String buildPrompt(String role, String productName, double askingPrice,
            Double currentOffer, List<String> chatHistory) {
        StringBuilder sb = new StringBuilder();
        sb.append("You are an AI trade negotiation assistant for a B2B industrial marketplace in Pune, India.\n");
        sb.append("Product: ").append(productName).append("\n");
        sb.append("Seller's asking price: ₹").append(String.format("%.0f", askingPrice)).append("\n");
        if (currentOffer != null) {
            sb.append("Buyer's current offer: ₹").append(String.format("%.0f", currentOffer)).append("\n");
        }
        if (!chatHistory.isEmpty()) {
            sb.append("Recent chat:\n");
            chatHistory.forEach(msg -> sb.append("  - ").append(msg).append("\n"));
        }
        sb.append("\n");

        if ("BUYER".equals(role)) {
            sb.append("Generate exactly 3 short, professional bargaining message suggestions for the BUYER.");
            sb.append(
                    " The buyer wants the best deal — suggest realistic counter-offers, volume discounts, or payment terms.");
            sb.append(" Keep each suggestion under 20 words.");
        } else {
            double margin = askingPrice * 0.12; // assume 12% margin
            double floorPrice = askingPrice - margin;
            sb.append("Generate exactly 3 short, professional response suggestions for the SELLER.");
            sb.append(
                    String.format(" The seller should not go below ₹%.0f (floor price with 12%% margin).", floorPrice));
            sb.append(" Suggest polite counter-offers, value justifications, or payment flexibility offers.");
            sb.append(" Keep each suggestion under 20 words.");
        }

        sb.append(
                "\nReturn ONLY a JSON array of 3 strings, no explanation, no markdown. Example: [\"msg1\",\"msg2\",\"msg3\"]");
        return sb.toString();
    }

    private List<String> parseGeminiResponse(String responseBody) throws Exception {
        JsonNode root = objectMapper.readTree(responseBody);
        String text = root.path("candidates").get(0)
                .path("content").path("parts").get(0)
                .path("text").asText();

        // Strip any markdown code fences Gemini might add
        text = text.replaceAll("```json|```", "").trim();

        JsonNode arr = objectMapper.readTree(text);
        List<String> suggestions = new ArrayList<>();
        arr.forEach(node -> suggestions.add(node.asText()));
        return suggestions.subList(0, Math.min(3, suggestions.size()));
    }

    /** Rule-based fallback when Gemini API key is not set or fails */
    private List<String> getFallbackSuggestions(String role, String productName,
            double askingPrice, Double currentOffer) {
        double offer = currentOffer != null ? currentOffer : askingPrice * 0.88;
        double counter = askingPrice * 0.92;
        double floor = askingPrice * 0.88;

        if ("BUYER".equals(role)) {
            return List.of(
                    String.format("I can offer ₹%.0f for immediate payment. Is that workable?", offer),
                    String.format("For a bulk order of 5+ units I'd expect ₹%.0f per unit.", floor),
                    "Can you offer a 30-day credit term at your listed price?");
        } else {
            return List.of(
                    String.format("Our best price given quality standards is ₹%.0f.", counter),
                    "We can offer free shipping and 6-month warranty at the listed price.",
                    String.format("For immediate payment we can do ₹%.0f — our absolute floor.", floor));
        }
    }
}
