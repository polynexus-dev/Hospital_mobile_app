# 🏥 192 Health System - Patient Mobile Application

> A production-grade, pixel-perfect, regulatory-compliant patient portal built with Flutter 3.29, Dart 3, BLoC Architecture, and Clean Architecture standards.

---

## 🌟 Visual Identity & Key Highlights

- **Pixel-Perfect UI**: Design built around soft light-blue (`#0284C7`), crisp whites, subtle border highlights (`#E2E8F0`), and soft shadows, matching the official 192 Health System design specification.
- **Single Configuration Environment (`.env`)**: Strict compliance with unified environment configuration (`API_BASE_URL=https://api.hospital192.com/api/v1`).
- **Clean Architecture Architecture**: Strict separation of concerns (Domain entities & contracts, Data datasources & models, Presentation BLoC & UI).
- **DPDP Act 2023 Compliant**: Guardian declaration for minor nominees (§14), explicit DPDP consent opt-in, and automatic PII masking (Phone numbers & Aadhaar).
- **NMC Guidelines Compliant**: Prescriptions with Doctor RMP registration numbers, qualifications, physical clinic address, and encrypted digital verification stamp.

---

## 📱 Modules & Features

### 1. Authentication & Onboarding
- **Splash Screen**: Animated logo with automated token check & session verification.
- **Onboarding Carousel**: Interactive multi-slide feature introduction.
- **Pixel-Perfect Login**: Phone number OTP authentication matching reference design.
- **OTP Verification**: Auto-focus 6-digit pin code input with retry timer.
- **Profile Completion**: Mandatory patient demographics collection (UHID generation, DOB, gender, blood group, address).
- **DPDP Consent**: Mandatory Data Protection consent agreement.

### 2. Dashboard & Shell Navigation
- **Main Shell**: Persistent bottom navigation bar with active tab indicators.
- **Home Dashboard**: Patient greeting, active appointment banner with Live OPD Queue Status pill, quick actions grid, upcoming doctor consultations, and health packages.
- **Profile & Family Members**: Profile settings, DPDP consent management, and Family Member / Nominee management with Guardian declaration for minors.

### 3. Hospitals, Doctors & Appointments
- **Hospital Directory**: Multi-hospital selector with location, contact info, and active emergency hotline.
- **Doctor Directory**: Search doctors by specialty, OPD timings, consultation fee, and experience.
- **Slot Selection**: Morning & Afternoon real-time slot selection with token generation.
- **Appointment Lifecycle**: View appointment history, reschedule slots, cancel with reason dialog, and Self Check-in upon reaching hospital geofence.
- **Live OPD Queue Tracker Sheet**: Real-time position tracking (`Your Token: A-14`, `Currently Serving: A-11`, estimated wait time).

### 4. Prescriptions & Health Records
- **Lab & Radiology Reports**: Downloadable diagnostic reports with instant PDF view options.
- **NMC Compliant Prescriptions**: View digital prescriptions with full RMP details, diagnosis, generic medication instructions, and digital verification seal.
- **Document Locker**: Upload health records, diagnostic PDFs, and lab reports with client-side AES-256 encryption.

### 5. Billing & Payments
- **Bills & Receipts**: Itemized IPD/OPD billing statements with breakdown of consultation, lab, and medicine costs.
- **Pay Online Sheet**: Razorpay/UPI mock integration modal for instant online bill settlement.

### 6. Value Added Healthcare Services
- **Health Packages & Camps**: Browse wellness health packages and community health camps with instant slot booking.
- **Teleconsultation Video Room**: Live video call UI with mute/video controls, remote doctor stream, and consultation notes.
- **AI Triage Assistant Bot**: Interactive chat assistant for symptom analysis, department recommendation, and preliminary guidance.
- **Insurance Claims Tracker**: Track cashless claim pre-authorization requests, TPA approval status, and claim history.
- **Notification Center**: Real-time push notifications for slot reminders, queue updates, and bill generation.

---

## 🛠️ Architecture & Tech Stack

```text
lib/
├── core/                  # Core utilities & design system
│   ├── config/            # Env config & app constants
│   ├── di/                # GetIt dependency injection registry
│   ├── error/             # Failures and Exceptions handling
│   ├── network/           # Dio client with Bearer auth interceptor
│   ├── router/            # GoRouter navigation configuration
│   ├── security/          # PII masking, token management, AES-256 encryption
│   └── theme/             # AppColors, AppTextStyles, AppSpacing, AppRadius
├── features/              # Clean Architecture feature modules
│   ├── appointments/      # Domain, Data, Presentation (BLoC & UI)
│   ├── assistant/         # AI Triage Bot feature
│   ├── auth/              # Auth BLoC, OTP, Profile Completion, DPDP
│   ├── doctors/           # Doctor directory & slot selection
│   ├── insurance/         # Pre-Auth & Claims tracking
│   ├── packages/          # Health packages & community camps
│   ├── payments/          # Billing statements & payment sheet
│   ├── profile/           # User profile & family member management
│   ├── records/           # Prescriptions & medical document locker
│   └── teleconsult/       # Video consultation room
└── shared/                # Atomic design system component library
    ├── theme/             # Tokenized styles
    └── widgets/           # AppButton, AppCard, AppTextField, SafeScaffold, AppAppBar
```

### Dependencies
- **State Management**: `flutter_bloc`, `bloc_concurrency`, `equatable`
- **Dependency Injection**: `get_it`
- **Routing**: `go_router`
- **Networking**: `dio`, `flutter_dotenv`
- **Security & Storage**: `flutter_secure_storage`, `shared_preferences`
- **Functional Programming**: `fpdart`

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (latest stable, Flutter 3.29+)
- Dart 3.0+

### Setup Instructions

1. **Clone & Navigate**:
   ```bash
   cd d:/Projects/hospital
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Verify Environment Config**:
   Ensure `.env` exists in the root directory:
   ```env
   API_BASE_URL=https://api.hospital192.com/api/v1
   APP_ENV=production
   ENCRYPTION_KEY=192HealthSystemSecretKey2026DPDP
   ```

4. **Run Code Analysis**:
   ```bash
   flutter analyze
   ```

5. **Run Unit & Widget Tests**:
   ```bash
   flutter test
   ```

6. **Launch Mobile App**:
   ```bash
   flutter run
   ```

---

## 📄 License & Compliance

Copyright © 2026 192 Health System. All rights reserved.  
Compliant with DPDP Act 2023, NMC RMP Regulations, and HIPAA Technical Safeguards. See [COMPLIANCE.md](COMPLIANCE.md) for full compliance mapping.
