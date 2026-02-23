package com.tradeportal.features.marketplace.controller;

import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.auth.repository.UserRepository;
import com.tradeportal.features.marketplace.entity.Product;
import com.tradeportal.features.marketplace.service.MarketplaceService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/inventory")
@RequiredArgsConstructor
public class InventoryController {

    private final MarketplaceService marketplaceService;
    private final UserRepository userRepository;
    private final String UPLOAD_DIR = "uploads/";

    @PostMapping("/upload-image")
    public ResponseEntity<Map<String, String>> uploadImage(@RequestParam("file") MultipartFile file) {
        try {
            String fileName = UUID.randomUUID().toString() + "_" + file.getOriginalFilename();
            Path path = Paths.get(UPLOAD_DIR + fileName);
            Files.copy(file.getInputStream(), path, StandardCopyOption.REPLACE_EXISTING);

            String fileUrl = "http://127.0.0.1:8080/uploads/" + fileName;
            return ResponseEntity.ok(Map.of("url", fileUrl));
        } catch (IOException e) {
            return ResponseEntity.status(500).body(Map.of("error", "Could not upload file: " + e.getMessage()));
        }
    }

    @PostMapping("/products")
    public ResponseEntity<Product> listProduct(@RequestBody Product product) {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        User seller = userRepository.findByEmail(email).orElseThrow();

        product.setSeller(seller);
        product.setVerified(seller.getVerificationStatus() == User.VerificationStatus.VERIFIED);

        return ResponseEntity.ok(marketplaceService.saveProduct(product));
    }

    @PostMapping("/bulk-upload")
    public ResponseEntity<Map<String, Object>> bulkUpload(@RequestParam("file") MultipartFile file) {
        // Mock CSV Processing
        String fileName = file.getOriginalFilename();
        int processedRows = 1250; // Simulated

        return ResponseEntity.ok(Map.of(
                "status", "SUCCESS",
                "fileName", fileName,
                "itemsImported", processedRows,
                "message", "Industrial catalog updated successfully across all Pune clusters."));
    }

    @GetMapping("/stats")
    public ResponseEntity<Map<String, Object>> getInventoryStats() {
        return ResponseEntity.ok(Map.of(
                "totalItems", 5430,
                "activeTenders", 12,
                "storageUsed", "45MB"));
    }
}
