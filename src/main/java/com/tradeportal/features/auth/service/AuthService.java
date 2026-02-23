package com.tradeportal.features.auth.service;

import com.tradeportal.core.security.JwtService;
import com.tradeportal.features.auth.entity.BusinessProfile;
import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.auth.repository.UserRepository;
import com.tradeportal.shared.dto.AuthRequest;
import com.tradeportal.shared.dto.AuthResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class AuthService {

        private final UserRepository userRepository;
        private final PasswordEncoder passwordEncoder;
        private final JwtService jwtService;
        private final AuthenticationManager authenticationManager;

        public AuthResponse register(AuthRequest request) {
                String email = request.getEmail() != null ? request.getEmail().toLowerCase() : null;
                var user = User.builder()
                                .email(email)
                                .password(passwordEncoder.encode(request.getPassword()))
                                .role(request.getRole())
                                .trustScore(70) // Initial trust score
                                .build();

                var businessProfile = BusinessProfile.builder()
                                .businessName(request.getBusinessName())
                                .location(request.getLocation())
                                .isGstVerified(false)
                                .user(user)
                                .build();

                user.setBusinessProfile(businessProfile);
                userRepository.save(user);

                var jwtToken = jwtService.generateToken(user);
                return AuthResponse.builder()
                                .token(jwtToken)
                                .email(user.getEmail())
                                .role(user.getRole().name())
                                .build();
        }

        public AuthResponse authenticate(AuthRequest request) {
                final String email = request.getEmail() != null ? request.getEmail().toLowerCase() : null;
                authenticationManager.authenticate(
                                new UsernamePasswordAuthenticationToken(
                                                email,
                                                request.getPassword()));
                var user = userRepository.findByEmail(email)
                                .orElseThrow();
                var jwtToken = jwtService.generateToken(user);
                return AuthResponse.builder()
                                .token(jwtToken)
                                .email(user.getEmail())
                                .role(user.getRole().name())
                                .build();
        }
}
