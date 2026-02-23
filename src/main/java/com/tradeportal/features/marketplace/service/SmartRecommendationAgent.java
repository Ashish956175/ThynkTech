package com.tradeportal.features.marketplace.service;

import com.tradeportal.features.marketplace.entity.Product;
import com.tradeportal.features.marketplace.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SmartRecommendationAgent {

    private final ProductRepository productRepository;

    public List<Product> getTrendingInPune() {
        return productRepository.findByLocationContainingIgnoreCase("Pune");
    }

    public List<Product> getRecommendedForUser(String industryType) {
        // Simple content-based filtering simulation
        return productRepository.findAll().stream()
                .filter(p -> p.getDescription().contains(industryType))
                .limit(5)
                .collect(Collectors.toList());
    }
}
