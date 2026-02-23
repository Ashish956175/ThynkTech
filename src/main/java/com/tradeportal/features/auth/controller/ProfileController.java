package com.tradeportal.features.auth.controller;

import com.tradeportal.features.auth.service.ProfileService;
import com.tradeportal.shared.dto.UserProfileDTO;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/profile")
@RequiredArgsConstructor
public class ProfileController {

    private final ProfileService profileService;

    @GetMapping
    public ResponseEntity<UserProfileDTO> getProfile() {
        return ResponseEntity.ok(profileService.getCurrentProfile());
    }

    @PutMapping
    public ResponseEntity<UserProfileDTO> updateProfile(@RequestBody UserProfileDTO dto) {
        return ResponseEntity.ok(profileService.updateProfile(dto));
    }

    @PostMapping("/verify-request")
    public ResponseEntity<UserProfileDTO> submitForVerification() {
        return ResponseEntity.ok(profileService.submitForVerification());
    }
}
