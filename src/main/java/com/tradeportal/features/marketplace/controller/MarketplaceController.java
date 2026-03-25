package com.tradeportal.features.marketplace.controller;

import com.tradeportal.features.marketplace.entity.Product;
import com.tradeportal.features.marketplace.service.MarketplaceService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/marketplace")
@RequiredArgsConstructor
@lombok.extern.slf4j.Slf4j
public class MarketplaceController {

    private final MarketplaceService marketplaceService;

    @GetMapping("/products")
    public List<Product> getProducts(@RequestParam(required = false) String search) {
        log.info("Marketplace /products request. Search: {}", search);
        if (search != null && !search.isBlank()) {
            List<Product> results = marketplaceService.searchProducts(search);
            log.info("Search '{}' returned {} products", search, results.size());
            return results;
        }
        List<Product> products = marketplaceService.getAllProducts();
        log.info("Returning {} marketplace products", products.size());
        return products;
    }

    @GetMapping("/products/{id}")
    public Product getProduct(@PathVariable Integer id) {
        return marketplaceService.getProductById(id);
    }
}
