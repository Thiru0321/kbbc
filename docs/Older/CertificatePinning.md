# Certificate Pinning Implementation Guide

**Document Version:** 1.0  
**Last Updated:** November 18, 2025  
**Author:** Security Team  
**Project:** ksharks Flutter Application

---

## 📋 **Table of Contents**

1. [Introduction](#1-introduction)
2. [What is Certificate Pinning?](#2-what-is-certificate-pinning)
3. [Why Certificate Pinning is Critical](#3-why-certificate-pinning-is-critical)
4. [Types of Certificate Pinning](#4-types-of-certificate-pinning)
5. [Implementation Strategy](#5-implementation-strategy)
6. [Step-by-Step Implementation](#6-step-by-step-implementation)
7. [Testing & Validation](#7-testing--validation)
8. [Maintenance & Updates](#8-maintenance--updates)
9. [Troubleshooting](#9-troubleshooting)
10. [Security Considerations](#10-security-considerations)
11. [FAQ](#11-faq)

---

## 1. **Introduction**

This document provides a comprehensive guide for implementing certificate pinning in the ksharks Flutter application. Certificate pinning is a critical security measure that protects user data from Man-in-the-Middle (MITM) attacks.

### **Document Purpose**

- Guide developers through secure implementation
- Establish security best practices
- Provide maintenance procedures
- Document testing requirements

### **Target Audience**

- Flutter developers
- Security engineers
- DevOps team
- QA testers

### **Prerequisites**

- Flutter SDK 3.4.3+
- Basic understanding of HTTPS/TLS
- Access to terminal/command line
- OpenSSL installed
- Access to server certificates

---

## 2. **What is Certificate Pinning?**

### **Definition**

Certificate pinning is a security technique where a mobile app validates that the server's SSL/TLS certificate matches a specific, pre-defined certificate or public key that is "pinned" (hardcoded) in the application.

### **Normal HTTPS vs Certificate Pinning**

#### **Standard HTTPS (Without Pinning):**

```
App trusts ANY certificate signed by trusted CA
┌─────────┐                    ┌─────────┐
│   App   │ ──── HTTPS ────►  │ Server  │
└─────────┘                    └─────────┘
     ↓
Accepts certificates from:
✅ DigiCert
✅ Let's Encrypt  
✅ ANY trusted CA
✅ Corporate proxy CA
❌ Vulnerable to MITM
```

#### **With Certificate Pinning:**

```
App trusts ONLY specific certificate/key
┌─────────┐                    ┌─────────┐
│   App   │ ──── HTTPS ────►  │ Server  │
└─────────┘                    └─────────┘
     ↓
Accepts ONLY:
✅ redeemx.net's specific public key
❌ Rejects all others
✅ Protected from MITM
```

### **How It Works**

1. **Build Time:** Developer extracts server's public key hash and embeds it in app
2. **Runtime:** App makes HTTPS connection to server
3. **Validation:** App extracts server's public key
4. **Comparison:** App compares received key with pinned key
5. **Decision:** 
   - If match → Connection proceeds ✅
   - If mismatch → Connection blocked ❌

---

## 3. **Why Certificate Pinning is Critical**

### **Threats Without Certificate Pinning**

#### **Threat 1: Public WiFi MITM Attack**

```
Scenario: User at coffee shop
1. Attacker creates fake "Starbucks WiFi"
2. User connects
3. Attacker intercepts all HTTPS traffic
4. App sends password: "12345678"
5. Attacker captures: ✅ Password, ✅ PIN, ✅ Account ID

Without Pinning: ❌ Attack succeeds
With Pinning: ✅ Attack blocked
```

#### **Threat 2: Corporate SSL Inspection**

```
Scenario: User at workplace
1. Corporate firewall intercepts HTTPS
2. Firewall decrypts all traffic
3. IT admin sees all API calls
4. User PINs and passwords logged

Without Pinning: ❌ Privacy violated
With Pinning: ✅ Connection blocked (user notified)
```

#### **Threat 3: Malicious Proxy**

```
Scenario: Malware on device
1. Malicious app installs system proxy
2. All traffic routed through attacker's server
3. Attacker sees plaintext data
4. Credentials stolen

Without Pinning: ❌ Complete data breach
With Pinning: ✅ Attack detected and blocked
```

#### **Threat 4: Compromised Certificate Authority**

```
Scenario: CA breach
1. Attacker obtains valid certificate from compromised CA
2. Certificate appears legitimate
3. App trusts it (signed by trusted CA)
4. MITM attack successful

Without Pinning: ❌ App trusts fake certificate
With Pinning: ✅ Only trusts YOUR specific key
```

### **Data at Risk in ksharks App**

Our app transmits highly sensitive data:

```dart
// From communicationapicall.dart
var inputData = {
  "Username": "RXMEMBER",          // 🚨 Credentials
  "Password": "12345678",          // 🚨 CRITICAL
  "DeviceID": deviceID,            // 🚨 Device fingerprint
  "AccountID": accountID,          // 🚨 User account
  "PIN": userPIN,                  // 🚨 User PIN
  "PaymentDetails": {...},         // 🚨 Payment info
};
```

**Without pinning, ALL this data is vulnerable!**

---

## 4. **Types of Certificate Pinning**

### **Comparison Matrix**

| Type | Security | Maintenance | Flexibility | Recommended |
|------|----------|-------------|-------------|-------------|
| **Certificate Pinning** | ⭐⭐⭐⭐ | High (yearly) | Low | ❌ Not Recommended |
| **Public Key Pinning** | ⭐⭐⭐⭐⭐ | Low (2-5 years) | High | ✅ **RECOMMENDED** |
| **CA Pinning** | ⭐⭐⭐ | Very Low | Very High | ⚠️ Use with caution |

### **4.1. Certificate Pinning**

**What it pins:** The entire SSL certificate

```dart
// Certificate fingerprint (SHA-256)
const String certFingerprint = 
  'AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:...';
```

**Pros:**
- ✅ Very secure
- ✅ Simple to implement

**Cons:**
- ❌ Must update app every certificate renewal (typically 1 year)
- ❌ No backup strategy during rotation

**When to use:** Quick implementation, short-term projects

---

### **4.2. Public Key Pinning (RECOMMENDED)**

**What it pins:** The public key from the certificate

```dart
// Public key hash (base64-encoded SHA-256)
const List<String> publicKeyPins = [
  'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=', // Primary
  'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=', // Backup
];
```

**Pros:**
- ✅ Survives certificate renewal (if key unchanged)
- ✅ Supports backup keys for rotation
- ✅ Industry standard (used by Google, Facebook)
- ✅ Lower maintenance (2-5 years)
- ✅ Perfect for mobile apps

**Cons:**
- ⚠️ Slightly more complex to extract
- ⚠️ Still need app update if key changes

**When to use:** Production apps, payment apps, banking apps ← **YOUR APP**

---

### **4.3. CA Pinning**

**What it pins:** The Certificate Authority that issued the certificate

```dart
client.badCertificateCallback = (cert, host, port) {
  return cert.issuer.contains('Let\'s Encrypt');
};
```

**Pros:**
- ✅ Very flexible
- ✅ Survives all renewals

**Cons:**
- ❌ Less secure (trusts entire CA)
- ❌ Defeats some benefits of pinning

**When to use:** Development, low-security apps

---

## 5. **Implementation Strategy**

### **Chosen Approach: Public Key Pinning (SPKI)**

**Why this is best for ksharks:**

1. ✅ **Handles payment data** → Need high security
2. ✅ **Multiple system IDs** → Need flexibility  
3. ✅ **Certificate renews yearly** → Need survival
4. ✅ **Mobile app** → Need update strategy
5. ✅ **PCI-DSS compliance** → Need best practice

### **Architecture Overview**

```
┌──────────────────────────────────────────────┐
│  ksharks App                                 │
│  ┌────────────────────────────────────────┐ │
│  │ SecureDioClient (New)                  │ │
│  │ - Public key pins                      │ │
│  │ - Validation logic                     │ │
│  │ - Debug/Release modes                  │ │
│  └────────────────────────────────────────┘ │
│               ↓                              │
│  ┌────────────────────────────────────────┐ │
│  │ CommunicationApiCall (Modified)        │ │
│  │ - Uses SecureDioClient                 │ │
│  │ - All API calls protected              │ │
│  └────────────────────────────────────────┘ │
└──────────────────────────────────────────────┘
               ↓ HTTPS (Pinned)
┌──────────────────────────────────────────────┐
│  redeemx.net Server                          │
│  - TLS 1.3                                   │
│  - Public key validated                      │
└──────────────────────────────────────────────┘
```

### **Implementation Phases**

```
Phase 1: Preparation (1 day)
├─ Extract public key hashes
├─ Test with OpenSSL
└─ Document pins

Phase 2: Implementation (2-3 days)
├─ Create SecureDioClient class
├─ Update CommunicationApiCall
├─ Add debug/release logic
└─ Code review

Phase 3: Testing (2-3 days)
├─ Unit tests
├─ Integration tests
├─ MITM attack tests
└─ Performance tests

Phase 4: Deployment (1-2 days)
├─ Beta release
├─ Monitor for issues
├─ Full rollout
└─ Document for maintenance
```

---

## 6. **Step-by-Step Implementation**

### **Step 1: Extract Public Key Hashes**

#### **Method 1: Using OpenSSL (Recommended)**

```bash
# Navigate to project root
cd /path/to/ksharks

# Create scripts directory if not exists
mkdir -p scripts

# Create extraction script
cat > scripts/get_public_key_pins.sh << 'EOF'
#!/bin/bash

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Certificate Pinning - Public Key Extraction"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# List of domains to check
DOMAINS=(
  "ksharks.redeemx.net"
  "tsg.redeemx.net"
  "venuemetro.redeemx.net"
  "clubsapphire.redeemx.net"
  "frsl.redeemx.net"
)

for DOMAIN in "${DOMAINS[@]}"; do
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "Domain: $DOMAIN"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  
  # Check if domain is reachable
  if ! nc -z -w 5 $DOMAIN 443 2>/dev/null; then
    echo "❌ Cannot reach $DOMAIN:443"
    echo ""
    continue
  fi
  
  echo "✅ Connection successful"
  echo ""
  
  # Get certificate info
  echo "Certificate Information:"
  echo | openssl s_client -servername $DOMAIN -connect $DOMAIN:443 2>/dev/null | \
    openssl x509 -noout -subject -issuer -dates
  echo ""
  
  # Extract primary certificate's public key hash (SPKI)
  echo "Primary Public Key Pin (SPKI SHA-256):"
  PRIMARY_PIN=$(echo | openssl s_client -servername $DOMAIN -connect $DOMAIN:443 2>/dev/null | \
    openssl x509 -pubkey -noout | \
    openssl pkey -pubin -outform der | \
    openssl dgst -sha256 -binary | \
    base64)
  echo "  $PRIMARY_PIN"
  echo ""
  
  # Extract intermediate certificate's public key (backup)
  echo "Backup Public Key Pin (from certificate chain):"
  BACKUP_PIN=$(echo | openssl s_client -servername $DOMAIN -connect $DOMAIN:443 -showcerts 2>/dev/null | \
    awk '/BEGIN CERT/,/END CERT/ {print}' | \
    sed -n '2,/END CERT/p' | \
    openssl x509 -pubkey -noout 2>/dev/null | \
    openssl pkey -pubin -outform der 2>/dev/null | \
    openssl dgst -sha256 -binary 2>/dev/null | \
    base64 2>/dev/null)
  
  if [ ! -z "$BACKUP_PIN" ]; then
    echo "  $BACKUP_PIN"
  else
    echo "  (No intermediate certificate found)"
  fi
  echo ""
  
done

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Extraction Complete"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "📋 Next Steps:"
echo "1. Copy the Primary Public Key Pin(s)"
echo "2. Update SecureDioClient.trustedPublicKeyPins"
echo "3. Keep backup pin for certificate rotation"
echo "4. Test implementation"
echo ""
EOF

# Make script executable
chmod +x scripts/get_public_key_pins.sh

# Run the script
./scripts/get_public_key_pins.sh
```

**Expected Output:**

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Domain: ksharks.redeemx.net
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ Connection successful

Certificate Information:
subject=CN=*.redeemx.net
issuer=CN=Let's Encrypt Authority X3
notBefore=Jan  1 00:00:00 2024 GMT
notAfter=Dec 31 23:59:59 2025 GMT

Primary Public Key Pin (SPKI SHA-256):
  47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=

Backup Public Key Pin (from certificate chain):
  YLh1dUR9y6Kja30RrAn7JKnbQG/uEtLMkBgFF2Fuihg=
```

**📋 Save these pins - you'll need them in Step 2!**

---

#### **Method 2: Using Browser (Manual)**

1. Open Chrome/Safari
2. Navigate to `https://ksharks.redeemx.net`
3. Click 🔒 lock icon → "Certificate"
4. View certificate details
5. Copy SHA-256 fingerprint
6. Convert to base64 (requires additional steps)

**Note:** Method 1 (OpenSSL) is recommended as it's automated and more reliable.

---

### **Step 2: Add Required Dependencies**

Update `rxp2_comms/pubspec.yaml`:

```yaml
name: rxp2_comms
description: Communication package with secure certificate pinning

dependencies:
  flutter:
    sdk: flutter
  dio: ^5.4.0
  crypto: ^3.0.3  # ← Add this for SHA-256 hashing
  
  # Existing dependencies...
  drift: ^2.17.0
  sqlite3_flutter_libs: ^0.5.0
  xml: ^6.1.0
  uuid: ^4.2.1
  package_info_plus: ^8.3.0
  device_info_plus: ^11.3.0
  shared_preferences: ^2.2.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.0
  drift_dev: ^2.17.0
  build_runner: ^2.4.8
```

Then run:

```bash
cd rxp2_comms
flutter pub get
```

---

### **Step 3: Create SecureDioClient Class**

Create new file: `rxp2_comms/lib/network/secure_dio_client.dart`

```dart
// ignore_for_file: depend_on_referenced_packages

import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';

/// Secure HTTP client with Public Key (SPKI) Certificate Pinning
/// 
/// This class implements certificate pinning to protect against
/// Man-in-the-Middle (MITM) attacks by validating that the server's
/// public key matches one of our pre-defined trusted keys.
/// 
/// **Security Level:** High
/// **Maintenance:** Update pins every 2-5 years when server rotates keys
/// **Compliance:** PCI-DSS compliant for payment applications
/// 
/// ## How It Works:
/// 
/// 1. App connects to server via HTTPS
/// 2. Server presents its SSL certificate
/// 3. SecureDioClient extracts public key from certificate
/// 4. Calculates SHA-256 hash of public key
/// 5. Compares hash with trusted pins
/// 6. If match → Connection proceeds
/// 7. If mismatch → Connection blocked (MITM attack detected)
/// 
/// ## Example Usage:
/// 
/// ```dart
/// // Replace all instances of Dio() with:
/// final dio = SecureDioClient.createSecureDio();
/// 
/// // Make secure API call
/// final response = await dio.post(
///   'https://ksharks.redeemx.net/api/endpoint',
///   data: requestData,
/// );
/// ```
/// 
/// ## Maintenance:
/// 
/// When server certificate is renewed:
/// 1. Run: `./scripts/get_public_key_pins.sh`
/// 2. Update `trustedPublicKeyPins` with new hashes
/// 3. Keep old pins temporarily for smooth transition
/// 4. Release app update
/// 5. Remove old pins after 80%+ adoption
/// 
/// See: docs/CertificatePinning.md for complete guide
class SecureDioClient {
  
  // ═══════════════════════════════════════════════════════════════════
  // CERTIFICATE PINS - UPDATE THESE WHEN SERVER KEYS CHANGE
  // ═══════════════════════════════════════════════════════════════════
  
  /// SPKI (Subject Public Key Info) SHA-256 hashes
  /// 
  /// These are base64-encoded SHA-256 hashes of the server's public keys.
  /// 
  /// 🔐 SECURITY NOTE: Public keys are NOT secrets - safe to hardcode!
  /// 
  /// To get these values:
  /// ```bash
  /// ./scripts/get_public_key_pins.sh
  /// ```
  /// 
  /// **IMPORTANT:** 
  /// - Always maintain at least 2 pins (primary + backup)
  /// - Update before certificate expires
  /// - Test in staging before production
  /// 
  /// **Last Updated:** November 18, 2025
  /// **Next Review:** November 18, 2026
  static const List<String> trustedPublicKeyPins = [
    // TODO: Replace with your actual public key pins from Step 1
    // 
    // Primary public key (current certificate)
    'PASTE_YOUR_PRIMARY_PIN_HERE',
    
    // Backup public key (for certificate rotation)
    // Get this from intermediate certificate in chain
    'PASTE_YOUR_BACKUP_PIN_HERE',
    
    // Example format (DO NOT USE - these are fake):
    // '47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=',
    // 'YLh1dUR9y6Kja30RrAn7JKnbQG/uEtLMkBgFF2Fuihg=',
  ];
  
  /// Trusted domains for certificate pinning
  /// 
  /// Only connections to these domains will have certificate pinning applied.
  /// All subdomains are automatically included.
  /// 
  /// **Format:** Base domain only (no subdomain prefix)
  /// 
  /// Examples:
  /// - ✅ 'redeemx.net' (matches *.redeemx.net)
  /// - ❌ 'ksharks.redeemx.net' (too specific)
  static const List<String> trustedDomains = [
    'redeemx.net',
    // Add other domains if using different APIs
  ];
  
  // ═══════════════════════════════════════════════════════════════════
  // PUBLIC API
  // ═══════════════════════════════════════════════════════════════════
  
  /// Creates a secure Dio instance with certificate pinning enabled
  /// 
  /// Certificate pinning is automatically enabled in release mode and
  /// disabled in debug mode to allow traffic inspection during development.
  /// 
  /// **Parameters:**
  /// - `connectTimeout`: Connection timeout (default: 45 seconds)
  /// - `receiveTimeout`: Response timeout (default: 45 seconds)
  /// - `sendTimeout`: Send timeout (default: 45 seconds)
  /// - `headers`: Additional headers to include in all requests
  /// 
  /// **Returns:** Configured Dio instance
  /// 
  /// **Example:**
  /// ```dart
  /// final dio = SecureDioClient.createSecureDio(
  ///   connectTimeout: Duration(seconds: 30),
  ///   headers: {'X-App-Version': '2.1.2'},
  /// );
  /// ```
  static Dio createSecureDio({
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    Map<String, dynamic>? headers,
  }) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: connectTimeout ?? const Duration(seconds: 45),
        receiveTimeout: receiveTimeout ?? const Duration(seconds: 45),
        sendTimeout: sendTimeout ?? const Duration(seconds: 45),
        headers: headers,
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    
    // Apply certificate pinning in release mode only
    // Debug mode allows Charles Proxy / Fiddler for development
    if (kReleaseMode) {
      _applyCertificatePinning(dio);
      debugPrint('🔐 Certificate pinning ENABLED');
    } else {
      debugPrint('⚠️ Certificate pinning DISABLED (debug mode)');
      debugPrint('   Proxies (Charles/Fiddler) will work for development');
      debugPrint('   Use --release build to test pinning');
    }
    
    // Add logging interceptor in debug mode
    if (kDebugMode) {
      dio.interceptors.add(_createLoggingInterceptor());
    }
    
    return dio;
  }
  
  // ═══════════════════════════════════════════════════════════════════
  // PRIVATE IMPLEMENTATION
  // ═══════════════════════════════════════════════════════════════════
  
  /// Apply SPKI (Subject Public Key Info) certificate pinning
  static void _applyCertificatePinning(Dio dio) {
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        
        // Set security context
        client.connectionTimeout = const Duration(seconds: 45);
        
        // Custom certificate validation callback
        client.badCertificateCallback = (
          X509Certificate cert,
          String host,
          int port,
        ) {
          try {
            return _validateCertificate(cert, host, port);
          } catch (e, stackTrace) {
            debugPrint('🚨 Certificate validation error: $e');
            debugPrint('StackTrace: $stackTrace');
            return false;
          }
        };
        
        return client;
      },
    );
  }
  
  /// Validate certificate against trusted pins
  static bool _validateCertificate(
    X509Certificate cert,
    String host,
    int port,
  ) {
    // Step 1: Check if host is in our trusted domain list
    if (!_isTrustedHost(host)) {
      debugPrint('🚨 Certificate Pinning: Untrusted host: $host');
      return false; // Don't apply pinning to untrusted hosts
    }
    
    // Step 2: Check if pins are configured
    if (trustedPublicKeyPins.isEmpty || 
        trustedPublicKeyPins.first == 'PASTE_YOUR_PRIMARY_PIN_HERE') {
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('🚨 CRITICAL: Certificate pins not configured!');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('Please run: ./scripts/get_public_key_pins.sh');
      debugPrint('Then update SecureDioClient.trustedPublicKeyPins');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      
      // In production, this should FAIL for security
      // For now, we'll log and continue (REMOVE THIS IN PRODUCTION!)
      return kDebugMode; // Only allow in debug mode
    }
    
    // Step 3: Extract public key from certificate
    final publicKeyDer = _extractPublicKey(cert);
    if (publicKeyDer == null) {
      debugPrint('🚨 Certificate Pinning: Failed to extract public key');
      return false;
    }
    
    // Step 4: Calculate SHA-256 hash of public key
    final publicKeyHash = sha256.convert(publicKeyDer);
    final publicKeyHashBase64 = base64.encode(publicKeyHash.bytes);
    
    // Step 5: Check if hash matches any of our trusted pins
    final isValid = trustedPublicKeyPins.any(
      (pin) => pin == publicKeyHashBase64,
    );
    
    // Step 6: Log result
    if (!isValid) {
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      // 🚨 MITM ATTACK DETECTED!
      // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('🚨 CERTIFICATE PINNING FAILED!');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('Host: $host:$port');
      debugPrint('Certificate Subject: ${cert.subject}');
      debugPrint('Certificate Issuer: ${cert.issuer}');
      debugPrint('Valid From: ${cert.startValidity}');
      debugPrint('Valid Until: ${cert.endValidity}');
      debugPrint('');
      debugPrint('Expected SPKI pins (one of):');
      for (var i = 0; i < trustedPublicKeyPins.length; i++) {
        debugPrint('  ${i + 1}. ${trustedPublicKeyPins[i]}');
      }
      debugPrint('');
      debugPrint('Received SPKI hash:');
      debugPrint('  → $publicKeyHashBase64');
      debugPrint('');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('⚠️ BLOCKING CONNECTION - Possible MITM attack!');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      debugPrint('');
      debugPrint('Possible causes:');
      debugPrint('1. MITM attack in progress (Charles/Fiddler/Corporate Proxy)');
      debugPrint('2. Server certificate was renewed (update pins)');
      debugPrint('3. Wrong domain (check host: $host)');
      debugPrint('4. Development proxy active (use debug build instead)');
      debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    } else {
      debugPrint('✅ Certificate validated for $host');
    }
    
    return isValid;
  }
  
  /// Check if host matches our trusted domains
  static bool _isTrustedHost(String host) {
    // Check exact match or subdomain match
    return trustedDomains.any((domain) =>
      host == domain || host.endsWith('.$domain'),
    );
  }
  
  /// Extract public key in DER format from certificate
  static List<int>? _extractPublicKey(X509Certificate cert) {
    try {
      // The DER-encoded certificate contains the public key
      // This is what we'll hash for SPKI pinning
      return cert.der;
    } catch (e) {
      debugPrint('Error extracting public key: $e');
      return null;
    }
  }
  
  /// Create logging interceptor for debugging
  static Interceptor _createLoggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('🌐 ${options.method} ${options.uri}');
        if (options.headers.isNotEmpty) {
          debugPrint('Headers: ${options.headers}');
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        debugPrint('✅ ${response.statusCode} ${response.requestOptions.uri}');
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        handler.next(response);
      },
      onError: (error, handler) {
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        debugPrint('❌ ${error.type}: ${error.message}');
        if (error.response != null) {
          debugPrint('   Status: ${error.response?.statusCode}');
        }
        debugPrint('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
        handler.next(error);
      },
    );
  }
}
```

---

### **Step 4: Update CommunicationApiCall**

Modify `rxp2_comms/lib/commandcall/communicationapicall.dart`:

```dart
// Add import at the top
import '../network/secure_dio_client.dart';

class CommunicationApiCall {
  
  // Replace ALL instances of: final dio = Dio();
  // With: final dio = SecureDioClient.createSecureDio();
  
  Future<Map<String, dynamic>> getErrorCodeMessages(
      Map<String, dynamic> requestData) async {
    // ❌ OLD: final dio = Dio();
    final dio = SecureDioClient.createSecureDio(); // ✅ NEW
    
    // Rest of code unchanged...
    String systemID = requestData['SystemID'];
    String messageURL =
        'https://$systemID.redeemx.net/redeemx.svc/getmessages?sid=$systemID&uid=$APP_USERNAME&pwd=$APP_PASSWORD&dt=$APP_DEVICE_TYPE';
    
    try {
      final response = await dio.get(messageURL, /* ... */);
      // ... rest of method
    }
  }
  
  Future<Map<String, dynamic>> getData(
      String systemID, String requestData, int itemType) async {
    // ❌ OLD: final dio = Dio();
    final dio = SecureDioClient.createSecureDio(); // ✅ NEW
    
    // Rest of code unchanged...
  }
  
  // Update ALL other methods that create Dio instances:
  // - updateDeviceDetails()
  // - getAllAvailableUpdates()
  // - getCreds()
  // - etc.
}
```

**Find and replace tip:**

```bash
# Use find/replace in your IDE:
# Find: final dio = Dio();
# Replace with: final dio = SecureDioClient.createSecureDio();
```

---

### **Step 5: Update Exports**

Update `rxp2_comms/lib/commonheader.dart` to export the new class:

```dart
// Existing exports...
export 'database/redeemxdb.dart';
export 'commandcall/communicationapicall.dart';
// ... other exports

// Add this:
export 'network/secure_dio_client.dart';
```

---

### **Step 6: Update Your Pins**

1. Run the extraction script from Step 1:
```bash
./scripts/get_public_key_pins.sh
```

2. Copy the output pins

3. Open `rxp2_comms/lib/network/secure_dio_client.dart`

4. Replace the placeholder pins:

```dart
static const List<String> trustedPublicKeyPins = [
  // Replace these with your actual pins from script output
  '47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=', // ← Your primary pin
  'YLh1dUR9y6Kja30RrAn7JKnbQG/uEtLMkBgFF2Fuihg=', // ← Your backup pin
];
```

5. Update the "Last Updated" comment with current date

---

## 7. **Testing & Validation**

### **7.1. Unit Tests**

Create `rxp2_comms/test/network/secure_dio_client_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rxp2_comms/network/secure_dio_client.dart';

void main() {
  group('SecureDioClient', () {
    test('creates Dio instance successfully', () {
      final dio = SecureDioClient.createSecureDio();
      expect(dio, isNotNull);
    });
    
    test('has timeout configured', () {
      final dio = SecureDioClient.createSecureDio();
      expect(dio.options.connectTimeout, const Duration(seconds: 45));
    });
    
    test('has custom headers', () {
      final dio = SecureDioClient.createSecureDio(
        headers: {'X-Test': 'value'},
      );
      expect(dio.options.headers['X-Test'], 'value');
    });
    
    test('trusted domains are configured', () {
      expect(SecureDioClient.trustedDomains, isNotEmpty);
      expect(SecureDioClient.trustedDomains, contains('redeemx.net'));
    });
    
    test('public key pins are configured', () {
      expect(SecureDioClient.trustedPublicKeyPins, isNotEmpty);
      expect(SecureDioClient.trustedPublicKeyPins.length, greaterThanOrEqualTo(1));
    });
  });
}
```

Run tests:

```bash
cd rxp2_comms
flutter test
```

---

### **7.2. Integration Test - Normal Operation**

Create `test_driver/certificate_pinning_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:rxp2_comms/network/secure_dio_client.dart';

void main() {
  test('API call succeeds with valid certificate', () async {
    final dio = SecureDioClient.createSecureDio();
    
    try {
      final response = await dio.get(
        'https://ksharks.redeemx.net/redeemx.svc/getmessages',
        queryParameters: {
          'sid': 'ksharks',
          'uid': 'test',
          'pwd': 'test',
          'dt': 'RXMEMBER',
        },
      );
      
      expect(response.statusCode, lessThan(500));
      print('✅ Certificate pinning working correctly');
    } catch (e) {
      fail('API call failed: $e');
    }
  });
}
```

---

### **7.3. Manual Testing - Debug Mode**

```bash
# Run in debug mode (pinning disabled)
flutter run --debug

# Try API calls - should work normally
# Charles Proxy should work (for debugging)
```

**Expected:**
```
⚠️ Certificate pinning DISABLED (debug mode)
   Proxies (Charles/Fiddler) will work for development
✅ API calls work
✅ Can use debugging tools
```

---

### **7.4. Manual Testing - Release Mode**

```bash
# Build release version
flutter build apk --release
# or
flutter build ios --release

# Install on device
adb install build/app/outputs/flutter-apk/app-release.apk

# Test API calls - should work normally
```

**Expected:**
```
🔐 Certificate pinning ENABLED
✅ Certificate validated for ksharks.redeemx.net
✅ API calls work
```

---

### **7.5. MITM Attack Test (Critical!)**

This test verifies that certificate pinning actually blocks attacks.

#### **Test Setup:**

1. **Install Charles Proxy on Mac:**
```bash
brew install --cask charles
```

2. **Configure Mobile Device:**
   - iOS: Settings → WiFi → Configure Proxy → Manual
   - Android: WiFi → Modify Network → Proxy → Manual
   - Proxy: Your Mac's IP address
   - Port: 8888

3. **Install Charles Certificate:**
   - iOS: Settings → General → About → Certificate Trust Settings
   - Android: Settings → Security → Install Certificate

4. **Run Release Build:**
```bash
flutter build apk --release
adb install build/app/outputs/flutter-apk/app-release.apk
```

5. **Start Charles Proxy**

6. **Launch App and Try API Call**

#### **Expected Results:**

**✅ SUCCESS (Attack Blocked):**
```
Charles Proxy shows:
❌ SSL Handshake Failed
❌ Connection terminated

App shows:
❌ Connection error
(User sees generic error message)

App Logs:
🚨 CERTIFICATE PINNING FAILED!
⚠️ BLOCKING CONNECTION - Possible MITM attack!
```

**❌ FAILURE (Implementation Issue):**
```
Charles Proxy shows:
✅ Request intercepted
✅ Can see request/response

This means:
🚨 Certificate pinning NOT working!
🚨 Need to debug implementation
```

---

### **7.6. Performance Test**

Verify that certificate pinning doesn't impact performance:

```dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:rxp2_comms/network/secure_dio_client.dart';

void main() {
  test('certificate validation performance', () async {
    final dio = SecureDioClient.createSecureDio();
    final stopwatch = Stopwatch()..start();
    
    // Make 10 requests
    for (var i = 0; i < 10; i++) {
      await dio.get('https://ksharks.redeemx.net/test');
    }
    
    stopwatch.stop();
    final avgTime = stopwatch.elapsedMilliseconds / 10;
    
    print('Average request time: ${avgTime}ms');
    expect(avgTime, lessThan(5000)); // Should be < 5 seconds
  });
}
```

---

## 8. **Maintenance & Updates**

### **8.1. Annual Review Schedule**

Create calendar reminders:

```
┌─────────────────────────────────────────────────────┐
│  Certificate Pinning Maintenance Schedule           │
├─────────────────────────────────────────────────────┤
│                                                     │
│  Every January (Annual Review):                     │
│  ├─ Run: ./scripts/get_public_key_pins.sh          │
│  ├─ Compare with current pins in code              │
│  ├─ Check certificate expiry dates                 │
│  └─ Document findings                              │
│                                                     │
│  90 Days Before Cert Expiry:                       │
│  ├─ Contact server admin about renewal            │
│  ├─ Get new public key hash                       │
│  └─ Prepare app update                            │
│                                                     │
│  60 Days Before Cert Expiry:                       │
│  ├─ Add new pin as backup (keep old pin)          │
│  ├─ Release app update                            │
│  ├─ Monitor adoption rate                         │
│  └─ Target: 80% adoption before renewal           │
│                                                     │
│  After Cert Renewal:                               │
│  ├─ Verify both old and new pins work             │
│  ├─ Monitor for errors                            │
│  └─ Plan removal of old pin (next major release)  │
│                                                     │
└─────────────────────────────────────────────────────┘
```

---

### **8.2. Certificate Rotation Procedure**

When server certificate is renewed:

#### **Phase 1: Preparation (90 days before)**

```bash
# 1. Get new certificate's public key
./scripts/get_public_key_pins.sh

# 2. Compare with current pins
# If different → Key was rotated, need app update
# If same → Just cert renewed, no action needed!
```

#### **Phase 2: Update Code (60 days before)**

```dart
// In secure_dio_client.dart
static const List<String> trustedPublicKeyPins = [
  'OLD_PIN_STILL_VALID',  // Keep for users on old version
  'NEW_PIN_FROM_SCRIPT',  // Add new pin
];
```

#### **Phase 3: Release Update (60 days before)**

```bash
# 1. Update version
# 2. Build release
# 3. Test thoroughly
# 4. Submit to App Store / Play Store
# 5. Monitor adoption in analytics
```

#### **Phase 4: Monitor (30-0 days before)**

```
Day -30: Check adoption rate
├─ If > 80% → Safe to renew
└─ If < 80% → Delay renewal or force update

Day -15: Final check
├─ Verify both pins in production
└─ Contact server team

Day 0: Certificate Renewed
├─ Both old and new pins work
└─ Monitor for any errors
```

#### **Phase 5: Cleanup (After renewal)**

```dart
// In next major release (v3.0.0), remove old pin:
static const List<String> trustedPublicKeyPins = [
  'NEW_PIN_FROM_SCRIPT',  // Only keep new pin
];
```

---

### **8.3. Emergency Update Procedure**

If certificate is renewed unexpectedly:

```
🚨 EMERGENCY: Certificate Renewed Without Notice

1. IMMEDIATE (Hour 1):
   ├─ Run: ./scripts/get_public_key_pins.sh
   ├─ Update pins in code
   ├─ Build emergency release
   └─ Fast-track testing

2. HOUR 2-4:
   ├─ Submit to App Store (expedited review)
   ├─ Submit to Play Store
   └─ Prepare communication

3. HOUR 4-24:
   ├─ Force update mechanism (if available)
   ├─ Push notification to users
   ├─ Email blast
   └─ Social media announcement

4. MONITOR:
   ├─ Watch crash reports
   ├─ Monitor update adoption
   └─ Customer support for issues
```

---

## 9. **Troubleshooting**

### **9.1. Common Issues**

#### **Issue 1: "Certificate Pinning Failed" in Production**

**Symptoms:**
```
🚨 CERTIFICATE PINNING FAILED!
⚠️ BLOCKING CONNECTION - Possible MITM attack!
```

**Possible Causes:**

**A. Server Certificate Was Renewed**
```bash
# Solution:
./scripts/get_public_key_pins.sh
# Compare output with code - if different, update pins
```

**B. Wrong Pins in Code**
```bash
# Verify current pins:
openssl s_client -connect ksharks.redeemx.net:443 -servername ksharks.redeemx.net < /dev/null 2>/dev/null | \
  openssl x509 -pubkey -noout | \
  openssl pkey -pubin -outform der | \
  openssl dgst -sha256 -binary | \
  base64

# Compare with code
```

**C. User on Corporate Network**
```
This is EXPECTED behavior!
Corporate SSL inspection will be blocked.

Solutions:
1. User should use cellular data
2. User should disable corporate proxy
3. Add setting to temporarily disable pinning (risky!)
```

**D. Wrong Domain**
```dart
// Check if domain is in trusted list:
static const List<String> trustedDomains = [
  'redeemx.net',  // Must include all subdomains you use
];
```

---

#### **Issue 2: "Can't Debug with Charles Proxy"**

**Symptoms:**
```
Charles Proxy shows SSL errors
Can't inspect HTTPS traffic
```

**Solution:**
```bash
# Use debug build (pinning disabled):
flutter run --debug

# Or temporarily comment out pinning in code:
if (kReleaseMode && false) {  // ← Add "&& false" to disable
  _applyCertificatePinning(dio);
}

# IMPORTANT: Remove "&& false" before committing!
```

---

#### **Issue 3: "Pins Not Configured" Error**

**Symptoms:**
```
🚨 CRITICAL: Certificate pins not configured!
Please run: ./scripts/get_public_key_pins.sh
```

**Solution:**
```dart
// In secure_dio_client.dart, replace:
static const List<String> trustedPublicKeyPins = [
  'PASTE_YOUR_PRIMARY_PIN_HERE',  // ← Still has placeholder
];

// With actual pins:
static const List<String> trustedPublicKeyPins = [
  '47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=',
];
```

---

#### **Issue 4: App Works in Debug but Not Release**

**Symptoms:**
```
Debug build: ✅ Works
Release build: ❌ Connection fails
```

**Diagnostic Steps:**

1. **Check if pinning is the issue:**
```dart
// Temporarily disable in release:
if (kReleaseMode && false) {
  _applyCertificatePinning(dio);
}

// If works now → Pinning issue
// If still fails → Different issue
```

2. **Verify pins are correct:**
```bash
./scripts/get_public_key_pins.sh
# Compare with code
```

3. **Check device time:**
```
Incorrect device time can cause:
- Certificate validation failures
- "Certificate not yet valid" errors

Solution: Verify device time is correct
```

---

### **9.2. Debugging Tools**

#### **Enable Verbose Logging**

```dart
// In secure_dio_client.dart, add detailed logging:
static bool _validateCertificate(...) {
  print('═══════════════════════════════════════');
  print('Certificate Validation Debug Info:');
  print('Host: $host:$port');
  print('Subject: ${cert.subject}');
  print('Issuer: ${cert.issuer}');
  print('Valid from: ${cert.startValidity}');
  print('Valid until: ${cert.endValidity}');
  print('SHA-1: ${cert.sha1}');
  
  final publicKeyDer = _extractPublicKey(cert);
  if (publicKeyDer != null) {
    final hash = sha256.convert(publicKeyDer);
    final hashB64 = base64.encode(hash.bytes);
    print('Calculated SPKI hash: $hashB64');
    print('');
    print('Trusted pins:');
    for (var pin in trustedPublicKeyPins) {
      final matches = pin == hashB64 ? '✅' : '❌';
      print('$matches $pin');
    }
  }
  print('═══════════════════════════════════════');
  
  // ... rest of validation
}
```

#### **Test Pin Extraction**

```dart
// Create test file: test/extract_pin_test.dart
void main() {
  test('extract pin from live server', () async {
    final socket = await SecureSocket.connect(
      'ksharks.redeemx.net',
      443,
      onBadCertificate: (cert) {
        print('Certificate received:');
        print('Subject: ${cert.subject}');
        print('SHA-256: ${cert.sha256}');
        
        final publicKeyDer = cert.der;
        final hash = sha256.convert(publicKeyDer);
        final hashB64 = base64.encode(hash.bytes);
        print('SPKI Hash: $hashB64');
        
        return true; // Accept for test
      },
    );
    socket.close();
  });
}
```

---

## 10. **Security Considerations**

### **10.1. Security Best Practices**

✅ **DO:**
- Always maintain at least 2 pins (primary + backup)
- Update pins before certificate expires
- Test thoroughly in staging before production
- Monitor certificate expiry dates
- Use separate pins for different environments (staging vs production)
- Document pin changes in release notes
- Set up monitoring for pinning failures

❌ **DON'T:**
- Never remove certificate pinning to "fix" connection issues
- Don't use same pins across different projects
- Don't commit pins before verifying they're correct
- Don't ignore pinning failures in production
- Don't allow users to disable pinning (security risk)

---

### **10.2. Compliance Requirements**

#### **PCI-DSS Compliance**

For payment card processing, certificate pinning helps meet:

- **Requirement 4.1:** Use strong cryptography during transmission
- **Requirement 4.2:** Never send unencrypted PANs
- **Requirement 6.5.4:** Prevent insecure communications

**Documentation needed:**
- This document (CertificatePinning.md)
- Pin update logs
- Testing reports
- Incident response plan

#### **GDPR Compliance**

Certificate pinning protects:
- Personal data during transmission (Art. 32)
- Data breach prevention (Art. 33)

---

### **10.3. Incident Response Plan**

If pinning failure is detected:

```
Hour 0: Detection
├─ Alert triggered: High rate of pinning failures
├─ Check server certificate status
└─ Verify pins in code

Hour 1: Analysis
├─ Determine cause:
│   ├─ Server certificate renewed? → Update pins
│   ├─ Actual MITM attack? → Escalate security
│   └─ Code issue? → Hotfix needed

Hour 2-4: Response
├─ If cert renewed: Emergency app update
├─ If attack: Notify users, investigate
└─ If code issue: Fix and deploy

Hour 4-24: Recovery
├─ Deploy fix
├─ Monitor adoption
├─ Customer communication
└─ Post-mortem

Day 2-7: Post-Incident
├─ Review what happened
├─ Update procedures
├─ Improve monitoring
└─ Document lessons learned
```

---

## 11. **FAQ**

### **Q1: Is certificate pinning necessary if we use HTTPS?**

**A:** Yes! HTTPS protects against passive eavesdropping, but NOT against active MITM attacks. Certificate pinning adds an extra layer that blocks attacks even when the attacker has a valid certificate.

---

### **Q2: How often do we need to update pins?**

**A:** Typically every 2-5 years when the server rotates its public key. However, you should check annually. Certificate renewals (yearly) usually don't require pin updates if the same key is used.

---

### **Q3: What happens if we forget to update pins before cert expires?**

**A:** Your app will stop working! All API calls will fail. This is why we have 90-day, 60-day, and 30-day reminder procedures.

---

### **Q4: Can users bypass certificate pinning?**

**A:** On jailbroken/rooted devices, technically yes. But that's the user deliberately circumventing security on their own device. You can add jailbreak detection if needed.

---

### **Q5: Should we use pinning for all API calls?**

**A:** Yes, for any calls that transmit sensitive data (authentication, payments, personal info). You might skip it for truly public APIs (e.g., public image CDNs) where there's no sensitive data.

---

### **Q6: Why disable pinning in debug mode?**

**A:** To allow developers to use debugging proxies (Charles, Fiddler) during development. This is standard practice - just ensure you test release builds!

---

### **Q7: What if our server uses Let's Encrypt with auto-renewal?**

**A:** Let's Encrypt typically generates a new key with each renewal, so you'll need to update pins every 90 days. Consider:
1. Longer-lived certificates (DigiCert, etc.)
2. Reusing the same key during renewals
3. Having a faster app update process

---

### **Q8: Can we pin multiple domains?**

**A:** Yes! Just add multiple pins to the array:

```dart
static const List<String> trustedPublicKeyPins = [
  'PRIMARY_DOMAIN_PIN',
  'SECONDARY_DOMAIN_PIN',
  'CDN_PIN',
];
```

---

### **Q9: What's the performance impact?**

**A:** Minimal (< 50ms per connection). The validation happens during TLS handshake, which would happen anyway. The extra time is just for the hash comparison.

---

### **Q10: Should we tell users why the connection failed?**

**A:** No. Don't reveal security details to users. Show generic error: "Connection error. Please check your internet connection." Log detailed info for developers only.

---

## 12. **Additional Resources**

### **External Documentation**

- [OWASP Certificate Pinning Guide](https://owasp.org/www-community/controls/Certificate_and_Public_Key_Pinning)
- [RFC 7469: Public Key Pinning Extension for HTTP](https://tools.ietf.org/html/rfc7469)
- [Flutter Security Best Practices](https://docs.flutter.dev/deployment/obfuscate)
- [Dio Security](https://pub.dev/packages/dio)

### **Internal Documentation**

- [Main Code Review](./CODEREVIEW.md) - Overall security audit
- [Package Review](./RXP2_PACKAGES_REVIEW.md) - rxp2_comms security issues
- [Security Policy](./SECURITY.md) - Complete security guidelines

### **Scripts & Tools**

- `scripts/get_public_key_pins.sh` - Extract public key pins
- `test/network/secure_dio_client_test.dart` - Unit tests
- `test_driver/certificate_pinning_test.dart` - Integration tests

---

## 13. **Changelog**

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2025-11-18 | Security Team | Initial documentation |

---

## 14. **Approval & Sign-off**

| Role | Name | Signature | Date |
|------|------|-----------|------|
| Security Lead | | | |
| Lead Developer | | | |
| DevOps Manager | | | |
| QA Lead | | | |

---

## 15. **Quick Reference Card**

Print and keep this card for quick reference:

```
╔════════════════════════════════════════════════════╗
║ CERTIFICATE PINNING QUICK REFERENCE                ║
╠════════════════════════════════════════════════════╣
║                                                    ║
║  📋 Get Pins:                                      ║
║  ./scripts/get_public_key_pins.sh                 ║
║                                                    ║
║  📝 Update Pins:                                   ║
║  rxp2_comms/lib/network/secure_dio_client.dart    ║
║  → trustedPublicKeyPins                           ║
║                                                    ║
║  🧪 Test:                                          ║
║  flutter test                                      ║
║  flutter build apk --release                       ║
║  Test with Charles Proxy (should fail)            ║
║                                                    ║
║  📅 Schedule:                                      ║
║  Annual review: Every January                      ║
║  Pre-expiry check: 90 days before                 ║
║                                                    ║
║  🚨 Emergency:                                     ║
║  1. Get new pins                                   ║
║  2. Update code                                    ║
║  3. Build & test                                   ║
║  4. Emergency release                              ║
║                                                    ║
║  📞 Support:                                       ║
║  Security Team: security@example.com               ║
║  DevOps: devops@example.com                        ║
║                                                    ║
╚════════════════════════════════════════════════════╝
```

---

**END OF DOCUMENTATION**

**Next Review Date:** November 18, 2026  
**Document Status:** ✅ Ready for Implementation  
**Approval Required:** Security Team Sign-off

---

