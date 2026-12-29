# 192 Health System - Technical & Regulatory Compliance Manual

## 1. Compliance Executive Summary
The **192 Health System Patient Application** is engineered in accordance with Indian healthcare regulations and digital data protection laws, specifically:
- **Digital Personal Data Protection (DPDP) Act 2023** (§14 Nominee Rights & Consent Management)
- **National Medical Commission (NMC) Guidelines** (Registered Medical Practitioner & Prescription Standards)
- **HIPAA Technical Controls** (In-transit & At-rest encryption, zero-trust token storage, volatile session memory)

---

## 2. Digital Personal Data Protection (DPDP) Act 2023 Compliance

### 2.1 Explicit Consent Architecture
- **Mandatory Consent Flow**: First-time users cannot access app features without accepting the DPDP Consent Agreement.
- **Granular Data Purpose**: Consent explicitly states that patient data (demographics, vitals, medical history) is collected solely for treatment, lab processing, and hospital appointment queue management.
- **Revocation Right**: Consent status is stored securely and can be managed via the Profile module.

### 2.2 Section 14 - Nominee & Family Member Management
- **Minor Rights**: Nominee creation for minors requires mandatory **Parent/Legal Guardian Declaration** checkbox verification.
- **Consent Binding**: Added family members are linked under the primary account with explicit relationship tags (`Child`, `Spouse`, `Parent`, `Sibling`, `Other`).
- **Data Access Isolation**: PII and health records of adult family members require explicit consent verification before display.

### 2.3 PII Masking & Data Minimization
All Sensitive Personal Data or Information (SPDI) rendered on UI components undergoes standard masking via `PiiMasker`:
- **Phone Numbers**: `9876543210` -> `98*****210`
- **Aadhaar / National ID**: `1234 5678 9012` -> `XXXX-XXXX-9012`
- **Email Addresses**: `patient@hospital.com` -> `p***t@hospital.com`

---

## 3. National Medical Commission (NMC) Prescription Standards

All digital prescriptions rendered within the app (`PrescriptionNmcHeader` component) comply with NMC standards for Registered Medical Practitioners (RMP):

1. **RMP Qualification & Registration**:
   - Doctor's Full Name & Degrees (e.g., `Dr. Rajesh Sharma, MD (Cardiology), DM`).
   - NMC Registration Number (e.g., `NMC-REG-2026-98102`).
   - Hospital / Clinic Physical Address & Helpline Contact.
2. **Patient Identifier Requirements**:
   - Unique Health Identifier (UHID) (e.g., `UHID1920001`).
   - Patient Name, Age, Gender, Date of Issue.
3. **Clinical Core**:
   - Official `Rx` emblem header.
   - Structured medication schema: Generic Name, Dosage, Frequency, Duration, Special Instructions.
   - Clinical Diagnosis / Chief Complaints.
4. **Digital Verification**:
   - Digital Seal / Verification Stamp displaying timestamp and encrypted verification hash.

---

## 4. Technical Security & Data Protection Architecture

### 4.1 Zero-Trust Token Management
- **Token Storage**: Auth Access & Refresh Tokens are persisted using hardware-backed secure storage (`FlutterSecureStorage`).
- **Volatile Token Storage**: Tokens are cached in-memory during session lifetime to eliminate disk I/O vulnerabilities.
- **Bearer Authorization Interceptor**: `DioClient` automatically attaches `Bearer <token>` to requests and automatically intercepts `401 Unauthorized` responses to initiate seamless refresh or redirect to login.

### 4.2 Auto Lock & Idle Session Protection
- **AppLockService**: Monitors user interaction across screens.
- **15-Minute Inactivity Lock**: Locks the app requiring PIN/Biometrics if left idle for 15 minutes.
- **30-Minute Inactivity Logout**: Clears volatile storage and invalidates sessions after 30 minutes of complete inactivity.

### 4.3 Data Encryption Standard
- **In-Transit**: Mandatory HTTPS / TLS 1.3 encryption for all REST endpoints (`https://api.hospital192.com/api/v1`).
- **At-Rest (Client side)**: Medical documents, PDF prescriptions, and cached user profile data are encrypted with AES-256 (`AppEncryptionService`).

---

## 5. Audit Logging & Verification Matrix

| Regulation / Standard | Feature Requirement | Implementation Reference | Status |
| :--- | :--- | :--- | :--- |
| **DPDP §14** | Guardian Declaration for Minor Nominees | `lib/features/profile/presentation/widgets/add_edit_family_member_sheet.dart` | **COMPLIANT** |
| **DPDP Consent** | Express Opt-In before Profile creation | `lib/features/auth/presentation/pages/dpdp_consent_page.dart` | **COMPLIANT** |
| **PII Protection** | Automatic Masking of Mobile & Aadhaar | `lib/core/security/pii_masker.dart` | **COMPLIANT** |
| **NMC Rules** | Doctor RMP Number & Hospital Address on Rx | `lib/features/records/presentation/widgets/prescription_nmc_header.dart` | **COMPLIANT** |
| **ISO 27001 / HIPAA** | Hardware-backed Key Storage | `lib/core/security/app_security_service.dart` | **COMPLIANT** |
| **Data Integrity** | AES-256 Encrypted Local Documents | `lib/core/security/app_encryption_service.dart` | **COMPLIANT** |
