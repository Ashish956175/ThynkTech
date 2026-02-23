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
        log.info("Request to fetch marketplace products. Search: {}", search);
        if (search != null && !search.isEmpty()) {
            return marketplaceService.searchProducts(search);
        }
        List<Product> products = marketplaceService.getAllProducts();
        log.info("Found {} products", products.size());
        return products;
    }

    @GetMapping("/products/{id}")
    public Product getProduct(@PathVariable Integer id) {
        return marketplaceService.getProductById(id);
    }

    @GetMapping("/test")
    public String test() {
        return "Marketplace API is reachable";
    }
}
