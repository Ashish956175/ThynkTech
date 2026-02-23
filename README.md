# TradePortal - AI-Powered B2B Marketplace

TradePortal is a premium, enterprise-grade B2B trading platform designed for Pune's MSME ecosystem. It features AI-driven negotiations, secure escrow flows, and a modern Glassmorphism 2.0 UI.

## 🚀 Key Features
- **AI Negotiation Agent**: Real-time counter-offers and deal success probability.
- **Secure Escrow**: Multi-step order tracking with payment safety.
- **Glassmorphism 2.0 UI**: Premium "Built for Bharat" aesthetics.
- **Marketplace**: Smarter search for industrial products (CNC, Hydraulics, etc.).

## 📂 Project Structure
- `/tradeportal_backend`: Spring Boot 3.4 Backend (Java 17)
- `/tradeportal_frontend`: Flutter Web/Mobile Frontend (Riverpod)

## 🛠️ Setup Instructions

### 1. Prerequisites
- Java 17
- Flutter SDK (stable)
- MySQL 8.0

### 2. Local Development
**Backend:**
1. Navigate to `tradeportal_backend`.
2. Create a MySQL database named `tradeportal`.
3. Update `src/main/resources/application.properties` with your credentials.
4. Run:
```bash
./mvnw clean spring-boot:run
```

**Frontend:**
1. Navigate to `tradeportal_frontend`.
2. Run:
```bash
flutter pub get
flutter run -d chrome
```

## 🔐 Credentials
- **Username**: `seller@bhosari.com` (Example)
- **Password**: `admin123`
- **DB Password**: `root956175` (as configured)

---
*Created as a deployable project for Pune Industrial Hub.*
