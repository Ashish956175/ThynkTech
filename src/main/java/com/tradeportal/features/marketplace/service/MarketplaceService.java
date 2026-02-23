package com.tradeportal.features.marketplace.service;

import com.tradeportal.features.marketplace.entity.Product;
import com.tradeportal.features.marketplace.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class MarketplaceService {

    private final ProductRepository productRepository;

    public List<Product> getAllProducts() {
        return productRepository.findAll();
    }

    public List<Product> searchProducts(String query) {
        return productRepository.findByNameContainingIgnoreCase(query);
    }

    public Product getProductById(Integer id) {
        return productRepository.findById(id).orElseThrow();
    }

    public Product saveProduct(Product product) {
        return productRepository.save(product);
    }
}
