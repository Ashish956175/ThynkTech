package com.tradeportal.features.admin.controller;

import com.tradeportal.features.admin.dto.SystemHealthDTO;
import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.auth.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.util.List;

@RestController
@RequestMapping("/api/v1/admin")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    private final UserRepository userRepository;

    @GetMapping("/system/health")
    public ResponseEntity<SystemHealthDTO> getSystemHealth() {
        MemoryMXBean memoryBean = ManagementFactory.getMemoryMXBean();
        long uptime = ManagementFactory.getRuntimeMXBean().getUptime();

        SystemHealthDTO health = SystemHealthDTO.builder()
                .totalMemory(memoryBean.getHeapMemoryUsage().getMax())
                .freeMemory(memoryBean.getHeapMemoryUsage().getUsed())
                .activeThreads(Thread.activeCount())
                .dbConnected(true) // Simplified for demo
                .uptime(uptime / 1000 / 60 + " minutes")
                .totalUsers(userRepository.count())
                .pendingVerifications(userRepository.countByVerificationStatus(User.VerificationStatus.PENDING))
                .build();

        return ResponseEntity.ok(health);
    }

    @GetMapping("/users/pending")
    public ResponseEntity<List<User>> getPendingUsers() {
        // This is a naive implementation; in production, use better filtering
        return ResponseEntity.ok(userRepository.findAll().stream()
                .filter(u -> u.getVerificationStatus() == User.VerificationStatus.PENDING)
                .toList());
    }

    @PostMapping("/users/{id}/verify")
    public ResponseEntity<String> verifyUser(@PathVariable Integer id, @RequestParam boolean approve) {
        return userRepository.findById(id).map(user -> {
            user.setVerificationStatus(approve ? User.VerificationStatus.VERIFIED : User.VerificationStatus.REJECTED);
            userRepository.save(user);
            return ResponseEntity.ok("User status updated to " + user.getVerificationStatus());
        }).orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/users/{id}/blacklist")
    public ResponseEntity<String> blacklistUser(@PathVariable Integer id) {
        return userRepository.findById(id).map(user -> {
            user.setBlacklisted(true);
            userRepository.save(user);
            return ResponseEntity.ok("User blacklisted successfully");
        }).orElse(ResponseEntity.notFound().build());
    }
}
