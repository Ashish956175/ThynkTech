package com.tradeportal.core.config;

import com.tradeportal.features.auth.entity.BusinessProfile;
import com.tradeportal.features.auth.entity.User;
import com.tradeportal.features.auth.repository.UserRepository;
import com.tradeportal.features.marketplace.entity.Product;
import com.tradeportal.features.marketplace.repository.ProductRepository;
import com.tradeportal.features.rfq.entity.Rfq;
import com.tradeportal.features.rfq.repository.RfqRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.List;

@Component
@RequiredArgsConstructor
public class DataInitializer implements CommandLineRunner {

        private final UserRepository userRepository;
        private final ProductRepository productRepository;
        private final RfqRepository rfqRepository;
        private final PasswordEncoder passwordEncoder;

        @Override
        public void run(String... args) throws Exception {
                if (userRepository.count() > 0)
                        return;

                // 1. Create Users
                User admin = User.builder()
                                .email("admin@tradeportal.com")
                                .password(passwordEncoder.encode("admin123"))
                                .fullName("System Governor")
                                .role(User.Role.ADMIN)
                                .trustScore(100)
                                .build();

                BusinessProfile adminProfile = BusinessProfile.builder()
                                .businessName("TradePortal Governance")
                                .location("HQ - Pune")
                                .isGstVerified(true)
                                .user(admin)
                                .build();
                admin.setBusinessProfile(adminProfile);

                User seller = User.builder()
                                .email("seller@industrial.com")
                                .password(passwordEncoder.encode("seller123"))
                                .fullName("Rajesh Kumar")
                                .role(User.Role.SELLER)
                                .trustScore(85)
                                .build();

                BusinessProfile sellerProfile = BusinessProfile.builder()
                                .businessName("Kumar Precision Tools")
                                .location("Bhosari MIDC")
                                .isGstVerified(true)
                                .user(seller)
                                .build();
                seller.setBusinessProfile(sellerProfile);

                User buyer = User.builder()
                                .email("buyer@tata.com")
                                .password(passwordEncoder.encode("buyer123"))
                                .fullName("Amit Shah")
                                .role(User.Role.BUYER)
                                .trustScore(90)
                                .build();

                BusinessProfile buyerProfile = BusinessProfile.builder()
                                .businessName("Tata Motors Procurement")
                                .location("Pimpri")
                                .isGstVerified(true)
                                .user(buyer)
                                .build();
                buyer.setBusinessProfile(buyerProfile);

                userRepository.saveAll(List.of(admin, seller, buyer));

                // 2. Create Pending Users for Governance Testing
                User pending1 = User.builder()
                                .email("verification_pending@msme.com")
                                .password(passwordEncoder.encode("pending123"))
                                .fullName("Rahul Deshmukh")
                                .role(User.Role.SELLER)
                                .trustScore(45)
                                .verificationStatus(User.VerificationStatus.PENDING)
                                .build();
                BusinessProfile pProfile1 = BusinessProfile.builder()
                                .businessName("Deshmukh Castings Ltd.")
                                .location("Bhosari")
                                .gstNumber("27AAACD1234F1Z1")
                                .isGstVerified(false)
                                .user(pending1)
                                .build();
                pending1.setBusinessProfile(pProfile1);

                User pending2 = User.builder()
                                .email("audit_required@precision.com")
                                .password(passwordEncoder.encode("pending123"))
                                .fullName("Suresh Patil")
                                .role(User.Role.BUYER)
                                .trustScore(62)
                                .verificationStatus(User.VerificationStatus.PENDING)
                                .build();
                BusinessProfile pProfile2 = BusinessProfile.builder()
                                .businessName("Patil Precision Works")
                                .location("Chakan MIDC")
                                .gstNumber("27BBBCD5678G1Z2")
                                .isGstVerified(false)
                                .user(pending2)
                                .build();
                pending2.setBusinessProfile(pProfile2);

                userRepository.saveAll(List.of(pending1, pending2));

                // 3. Create Products
                Product p1 = Product.builder()
                                .name("Heavy Duty CNC Lathe X1")
                                .description("High-precision industrial lathe for automotive parts manufacturing.")
                                .price(4200000.0)
                                .moq(1)
                                .location("Bhosari")
                                .deliveryEstimate("15 Days")
                                .seller(seller)
                                .isVerified(true)
                                .build();

                Product p2 = Product.builder()
                                .name("Industrial Air Compressor 500L")
                                .description("Silent heavy-duty air compressor with 3-phase motor.")
                                .price(185000.0)
                                .moq(1)
                                .location("Chakan")
                                .deliveryEstimate("7 Days")
                                .seller(seller)
                                .isVerified(true)
                                .build();

                productRepository.saveAll(List.of(p1, p2));

                // 3. Create initial RFQs
                Rfq r1 = Rfq.builder()
                                .productName("Urgent: 500kg Bulk Cotton Fiber")
                                .description("Sourcing high-grade cotton fiber for textile unit.")
                                .targetPrice(250000.0)
                                .quantity(500)
                                .location("Baramati Cluster")
                                .buyer(buyer)
                                .status(Rfq.RfqStatus.OPEN)
                                .createdAt(LocalDateTime.now())
                                .build();

                rfqRepository.save(r1);

                System.out.println(">>> PRODUCTION DATA SEEDED SUCCESSFULLY <<<");
        }
}
