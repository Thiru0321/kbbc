# RXPATRON 2.0 - Codebase Architecture Documentation

**Date:** December 16, 2025  
**Version:** 2.1.2+46  
**Author:** AI Code Analyzer  
**Status:** ✅ Comprehensive Review Complete

---

## 📋 Table of Contents

1. [Overview](#overview)
2. [Project Structure](#project-structure)
3. [Main Application Architecture](#main-application-architecture)
4. [Dependency Injection](#dependency-injection)
5. [State Management](#state-management)
6. [Data Flow](#data-flow)
7. [Database Layer](#database-layer)
8. [Network Layer](#network-layer)
9. [Security Architecture](#security-architecture)
10. [Platform Integration](#platform-integration)
11. [Package Dependencies](#package-dependencies)
12. [Configuration Management](#configuration-management)

---

## 1. Overview

The RXPATRON 2.0 application ecosystem is a **Flutter-based** club/loyalty management platform consisting of a main application (**ksharks**) and five supporting packages. The architecture follows **Clean Architecture** principles with clear separation between presentation, domain, and data layers.

### Architecture Diagram

```
┌──────────────────────────────────────────────────────────────────┐
│                      KSHARKS (Main App)                          │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                    Presentation Layer                        │ │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │ │
│  │  │   Widgets   │  │   Screens   │  │      Navigation     │  │ │
│  │  └─────────────┘  └─────────────┘  └─────────────────────┘  │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                              ↓ ↑                                 │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │                     State Management                         │ │
│  │           BLoC Pattern (flutter_bloc ^9.0.0)                │ │
│  └─────────────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────────────┘
                              ↓ ↑
┌──────────────────────────────────────────────────────────────────┐
│                     RXP2_COMMON (Shared Core)                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐   │
│  │    Domain    │  │     Data     │  │    Presentation      │   │
│  │  - Entities  │  │  - Models    │  │  - BLoCs             │   │
│  │  - UseCases  │  │  - DataSrc   │  │  - Events/States     │   │
│  │  - Repos     │  │  - RepoImpl  │  │                      │   │
│  └──────────────┘  └──────────────┘  └──────────────────────┘   │
└──────────────────────────────────────────────────────────────────┘
                              ↓ ↑
┌──────────────────────────────────────────────────────────────────┐
│                     RXP2_COMMS (Communication)                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐   │
│  │  Command     │  │   Database   │  │      Network         │   │
│  │  Handlers    │  │  (Drift DB)  │  │   (SecureDio)        │   │
│  └──────────────┘  └──────────────┘  └──────────────────────┘   │
└──────────────────────────────────────────────────────────────────┘
                              ↓ ↑
┌──────────────────────────────────────────────────────────────────┐
│                    Platform Services                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐   │
│  │ rxp2_keychain│  │  rxp2_rbase  │  │  rxp2_apple_passkit  │   │
│  │ (Secure Store)│ │ (Deep Links) │  │  (Apple Wallet)      │   │
│  └──────────────┘  └──────────────┘  └──────────────────────┘   │
└──────────────────────────────────────────────────────────────────┘
```

---

## 2. Project Structure

### 2.1 Main Application (ksharks)

```
ksharks/
├── lib/
│   ├── main.dart                    # Application entry point
│   ├── firebase_options.dart        # Firebase configuration
│   ├── app/
│   │   ├── config/
│   │   │   └── app_config.dart      # Environment configuration
│   │   ├── constant/
│   │   │   ├── constant.dart        # App constants
│   │   │   ├── colors.dart          # Color definitions
│   │   │   ├── deviceappfeatures.dart # Feature flags
│   │   │   └── strings.dart         # String constants
│   │   ├── injection.dart           # Dependency injection setup
│   │   ├── presentation/
│   │   │   ├── common/              # Shared UI components
│   │   │   ├── facilities/          # Facility screens
│   │   │   ├── home/                # Home page
│   │   │   ├── item/                # Item pages
│   │   │   └── registration/        # Registration flows
│   │   ├── services/
│   │   │   ├── navigation_service.dart
│   │   │   ├── refresh_service.dart
│   │   │   └── secure_storage_service.dart
│   │   ├── state/
│   │   │   └── app_state.dart       # Global app state
│   │   └── utils/
│   │       ├── compute_utils.dart
│   │       └── error_handler.dart
│   ├── common/                      # Shared utilities
│   ├── push/                        # Push notification handling
│   ├── popup/                       # Popup components
│   ├── profilescreen/               # Profile management
│   ├── registerpage/                # Registration pages
│   ├── screens/                     # Additional screens
│   └── upgrader/                    # App upgrade handling
├── assets/                          # Images, fonts, icons
├── android/                         # Android platform code
├── ios/                             # iOS platform code
├── test/                            # Test files
└── docs/                            # Documentation
```

### 2.2 Shared Packages Structure

```
rxp2_common/                         # Shared business logic
├── lib/
│   ├── data/
│   │   ├── datasources/             # API data sources
│   │   ├── models/                  # Data transfer objects
│   │   └── repositories/            # Repository implementations
│   ├── domain/
│   │   ├── entities/                # Business entities
│   │   ├── repositories/            # Repository contracts
│   │   └── usecases/                # Business logic
│   └── presentation/
│       ├── deviceconfig/bloc/       # Device config BLoC
│       ├── items/bloc/              # Items BLoC
│       └── navigation/cubit/        # Navigation state

rxp2_comms/                          # Communication layer
├── lib/
│   ├── commandcall/                 # 20+ API command handlers
│   ├── common/                      # Shared utilities
│   ├── config/                      # Configuration
│   ├── constant/                    # Constants
│   ├── database/                    # Drift database
│   ├── models/                      # Response models
│   └── network/                     # Network client

rxp2_rbase/                          # Deep linking & analytics
├── lib/
│   ├── enhanced_deeplink.dart       # Main deep link SDK
│   └── src/
│       ├── models.dart              # Data models
│       ├── network_manager.dart     # Network handling
│       ├── storage_manager.dart     # Local storage
│       └── analytics_manager.dart   # Analytics tracking

rxp2_keychain/                       # Secure storage
├── lib/
│   └── flutter_keychain.dart        # Keychain API
├── android/                         # Android Keystore
└── ios/                             # iOS Keychain

rxp2_apple_passkit/                  # Apple Wallet
├── lib/
│   ├── apple_passkit.dart           # Export file
│   └── src/
│       ├── apple_passkit.dart       # PassKit API
│       └── apple_pk_pass.dart       # Pass model
└── ios/                             # Native iOS code
```

---

## 3. Main Application Architecture

### 3.1 Entry Point (main.dart)

```dart
void main() {
  runZonedGuarded<Future<void>>(() async {
    // 1. Initialize Flutter binding
    WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
    
    // 2. Initialize secure credential storage
    await CredentialProvider.initialize();
    await PinEncryption.initialize();
    
    // 3. Preserve splash screen
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
    
    // 4. Set orientation
    SystemChrome.setPreferredOrientations([...]);
    
    // 5. Initialize dependency injection
    dependencyinjection.init();
    
    // 6. Initialize Firebase
    await Firebase.initializeApp(...);
    
    // 7. Configure crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    
    // 8. Initialize app configuration
    RxpAppConfig.initialize(...);
    
    // 9. Run application
    runApp(
      BlocProvider(
        create: (_) => ItemBloc(locator()),
        child: RXP2App(),
      ),
    );
  }, (error, stack) => FirebaseCrashlytics.instance.recordError(error, stack));
}
```

### 3.2 Application Configuration

The app uses environment-based configuration through `--dart-define`:

```dart
// lib/app/config/app_config.dart
class AppConfig {
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );
  
  static const String systemID = String.fromEnvironment(
    'SYSTEM_ID',
    defaultValue: 'ksharks',
  );
  
  static bool get isProduction => environment == 'prod';
  static bool get isDevelopment => environment == 'dev';
  
  static String get storage => 
      isProduction ? storageBaseUrl : devStorageBaseUrl;
}
```

**Build Commands:**
```bash
# Development
flutter run --dart-define=SYSTEM_ID=ksharks --dart-define=ENVIRONMENT=dev

# Production
flutter build apk --dart-define=SYSTEM_ID=ksharks --dart-define=ENVIRONMENT=prod
```

---

## 4. Dependency Injection

### 4.1 GetIt Configuration

```dart
// lib/app/injection.dart
final locator = GetIt.instance;

Future<void> init() async {
  // HTTP Client
  locator.registerLazySingleton(() => http.Client());

  // Device Configuration
  locator.registerLazySingleton(() => GetDeviceConfig(
      repository: locator(), inputData: deviceConfigRequestData));
  locator.registerFactory(() => DeviceConfigBloc(locator()));
  locator.registerLazySingleton<DeviceConfigRepository>(
      () => DeviceConfigRepositoryImpl(deviceconfigDataSource: locator()));

  // Item Management
  locator.registerLazySingleton(() => GetItem(repository: locator(), inputData: {}));
  locator.registerFactory(() => ItemBloc(locator()));
  locator.registerLazySingleton<ItemRepository>(
      () => ItemRepositoryImpl(itemDataSource: locator()));
  locator.registerLazySingleton<ItemDataSource>(
      () => ItemDataSourceImpl(client: locator()));

  // Core Services
  locator.registerLazySingleton<AppState>(() => AppState.instance);
  locator.registerLazySingleton<NavigationService>(() => NavigationService());
  locator.registerLazySingleton<RefreshService>(() => RefreshService());
  locator.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
  locator.registerLazySingleton<ErrorHandler>(() => ErrorHandler());
}
```

### 4.2 Dependency Graph

```
GetIt (Service Locator)
├── http.Client (HTTP requests)
├── DeviceConfigBloc
│   └── GetDeviceConfig (UseCase)
│       └── DeviceConfigRepository
│           └── DeviceConfigDataSource
├── ItemBloc
│   └── GetItem (UseCase)
│       └── ItemRepository
│           └── ItemDataSource
├── AppState (Singleton)
├── NavigationService
├── RefreshService
├── SecureStorageService
└── ErrorHandler
```

---

## 5. State Management

### 5.1 BLoC Pattern Implementation

The application uses **flutter_bloc** for state management with the following patterns:

#### Item BLoC Structure

```dart
// Events
abstract class ItemEvent extends Equatable {}

class GetItemsEvent extends ItemEvent {
  final Map<String, dynamic> input;
  GetItemsEvent({required this.input});
}

// States
abstract class ItemState extends Equatable {}

class ItemInitial extends ItemState {}
class ItemLoading extends ItemState {}
class ItemLoaded extends ItemState {
  final List<ItemCompData> items;
  ItemLoaded({required this.items});
}
class ItemError extends ItemState {
  final String message;
  ItemError({required this.message});
}

// BLoC
class ItemBloc extends Bloc<ItemEvent, ItemState> {
  final GetItem getItem;

  ItemBloc(this.getItem) : super(ItemInitial()) {
    on<GetItemsEvent>(_onGetItems);
  }

  Future<void> _onGetItems(
    GetItemsEvent event,
    Emitter<ItemState> emit,
  ) async {
    emit(ItemLoading());
    final result = await getItem(event.input);
    result.fold(
      (failure) => emit(ItemError(message: failure.message)),
      (items) => emit(ItemLoaded(items: items)),
    );
  }
}
```

### 5.2 BLoC Usage Pattern

```dart
// In Widget
BlocProvider(
  create: (_) => ItemBloc(locator()),
  child: BlocBuilder<ItemBloc, ItemState>(
    builder: (context, state) {
      if (state is ItemLoading) {
        return CircularProgressIndicator();
      }
      if (state is ItemLoaded) {
        return ListView.builder(
          itemCount: state.items.length,
          itemBuilder: (_, i) => ItemCard(item: state.items[i]),
        );
      }
      if (state is ItemError) {
        return Text(state.message);
      }
      return SizedBox();
    },
  ),
)
```

---

## 6. Data Flow

### 6.1 Clean Architecture Flow

```
UI Layer (Widget)
    ↓ dispatch(Event)
BLoC (State Management)
    ↓ execute()
Use Case (Business Logic)
    ↓ getData()
Repository (Contract)
    ↓ fetch()
Data Source (Implementation)
    ↓ request()
API / Database
```

### 6.2 Example: Fetching Items

```dart
// 1. UI dispatches event
context.read<ItemBloc>().add(GetItemsEvent(input: requestData));

// 2. BLoC handles event
class ItemBloc {
  Future<void> _onGetItems(event, emit) async {
    emit(ItemLoading());
    final result = await getItem(event.input);
    // ...
  }
}

// 3. Use Case executes
class GetItem {
  final ItemRepository repository;
  
  Future<Either<Failure, List<Item>>> call(Map input) async {
    return await repository.getItems(input);
  }
}

// 4. Repository implementation
class ItemRepositoryImpl implements ItemRepository {
  final ItemDataSource dataSource;
  
  Future<Either<Failure, List<Item>>> getItems(input) async {
    try {
      final items = await dataSource.fetchItems(input);
      return Right(items);
    } catch (e) {
      return Left(ServerFailure());
    }
  }
}

// 5. Data Source makes API call
class ItemDataSourceImpl implements ItemDataSource {
  Future<List<Item>> fetchItems(input) async {
    final response = await Common.performCommand502(input);
    return parseItems(response);
  }
}
```

---

## 7. Database Layer

### 7.1 Drift Database (SQLite)

The application uses **Drift** (formerly Moor) for local database operations.

```dart
// lib/database/redeemx.dart
@DriftDatabase(include: {'redeemx.drift'})
class RedeemxDB extends _$RedeemxDB {
  RedeemxDB() : super(_opendbConnection());
  
  @override
  int get schemaVersion => 14;
  
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from >= 10) {
        await m.alterTable(TableMigration(deviceConfig, newColumns: [
          deviceConfig.paymentGateway,
          deviceConfig.gPGatewayMerchantID,
          deviceConfig.isGPSandBox,
          deviceConfig.applePayMerchantID,
          deviceConfig.deepLinkProvider
        ]));
      }
    }
  );
}
```

### 7.2 Database Tables

| Table | Purpose |
|-------|---------|
| `deviceConfig` | Device & app configuration |
| `itemComp` | Item component data |
| `giftShopComp` | Gift shop items |
| `ticketComp` | Ticket data |
| `itemInfo` | Item metadata |
| `userInfo` | User profile data |
| `message` | Messages |
| `uiMsgStack` | UI message queue |
| `nodes` | Node hierarchy |
| `notificationInbox` | Push notifications |
| `subSystems` | Subsystem data |
| `tags` | Tag definitions |

### 7.3 Table Operations

```dart
// Example: DeviceConfig operations
class DeviceConfigTable {
  Future<String> getChannelID() async {
    final config = await Common.database?.select(deviceConfig).getSingle();
    return config?.channelID ?? '';
  }
  
  Future<void> saveDeviceConfig(DeviceConfigData data) async {
    await Common.database?.into(deviceConfig).insert(data);
  }
}
```

---

## 8. Network Layer

### 8.1 Secure Dio Client

```dart
// lib/network/secure_dio_client.dart
class SecureDioClient {
  // SPKI certificate pinning (production only)
  static const List<String> trustedPublicKeyPins = [
    // SHA-256 hashes of server public keys
  ];
  
  static const List<String> trustedDomains = [
    'redeemx.net',
  ];
  
  static Dio createSecureDio({
    Duration? connectTimeout,
    Duration? receiveTimeout,
  }) {
    final dio = Dio(BaseOptions(
      connectTimeout: connectTimeout ?? Duration(seconds: 45),
      receiveTimeout: receiveTimeout ?? Duration(seconds: 45),
    ));
    
    // Apply certificate pinning in release mode
    if (kReleaseMode && trustedPublicKeyPins.isNotEmpty) {
      _applyCertificatePinning(dio);
    }
    
    return dio;
  }
}
```

### 8.2 API Communication Pattern

The application uses a **command-based** API communication pattern:

```dart
// Command structure
class CommunicationApiCall {
  Future<Map<String, dynamic>> performCommand(
    String commandID,
    Map<String, dynamic> requestData,
  ) async {
    // 1. Build XML request
    final xmlRequest = buildXMLRequest(commandID, requestData);
    
    // 2. Make HTTP POST
    final response = await dio.post(apiUrl, data: xmlRequest);
    
    // 3. Parse XML response
    final result = parseXMLResponse(response.data);
    
    return result;
  }
}
```

### 8.3 Command Types

| Command | Purpose |
|---------|---------|
| 802 | Device configuration setup |
| 502 | Fetch item components |
| 205 | Change PIN |
| 206 | Tier distance |
| 401 | Send SMS |
| 407 | Points transfer |
| 727 | Update patron tags |

---

## 9. Security Architecture

### 9.1 Credential Management

```dart
// lib/constant/credential_provider.dart
class CredentialProvider {
  static Future<void> initialize() async {
    // Load credentials from secure storage
    await FlutterKeychain.get(key: 'app_password');
  }
  
  static String getPassword() {
    // Return securely stored password
    return _securePassword;
  }
}
```

### 9.2 PIN Encryption

```dart
// lib/constant/pin_encryption.dart
class PinEncryption {
  static Future<void> initialize() async {
    // Initialize encryption keys
  }
  
  static String encrypt(String pin) {
    // Encrypt PIN before storage
    return encryptedPin;
  }
  
  static String decrypt(String encryptedPin) {
    // Decrypt PIN for use
    return decryptedPin;
  }
}
```

### 9.3 Keychain Integration

```dart
// Using rxp2_keychain for sensitive data
class SecureStorageService {
  Future<void> saveToken(String token) async {
    await FlutterKeychain.put(
      key: 'user_token',
      value: token,
      keychainService: Constant.rxmemberKeychainService,
    );
  }
  
  Future<String?> getToken() async {
    return await FlutterKeychain.get(
      key: 'user_token',
      keychainService: Constant.rxmemberKeychainService,
    );
  }
}
```

---

## 10. Platform Integration

### 10.1 Firebase Services

```dart
// Initialized in main.dart
await Firebase.initializeApp(
  name: "ksharks",
  options: DefaultFirebaseOptions.currentPlatform,
);

// Crashlytics
FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;

// Analytics
FirebaseAnalytics.instance;
```

### 10.2 Push Notifications

```dart
// Firebase Messaging setup
FirebaseMessaging.instance.getToken().then((token) {
  // Save device token for push notifications
});

FirebaseMessaging.onMessage.listen((message) {
  // Handle foreground messages
});

FirebaseMessaging.onMessageOpenedApp.listen((message) {
  // Handle notification tap
});
```

### 10.3 Deep Linking (rxp2_rbase)

```dart
// Enhanced Deep Link SDK
class EnhancedDeeplink {
  static Future<EnhancedDeeplink> initialize({
    required String apiKey,
    String baseURL = 'https://your-domain.com',
  }) async {
    // Initialize SDK
  }
  
  Future<DeeplinkData?> handleIncomingURL(String url) async {
    // Process deep link
  }
  
  Future<DeeplinkData?> handleDeferredData() async {
    // Handle deferred deep links (first install)
  }
}
```

### 10.4 Apple PassKit

```dart
// Apple Wallet integration
class ApplePassKit {
  Future<bool> isPassLibraryAvailable() async;
  Future<bool> canAddPasses() async;
  Future<void> addPass(Uint8List pass) async;
  Future<List<ApplePkPass>> passes() async;
  Future<bool> containsPass(Uint8List pass) async;
  Future<bool> removePass(String passTypeIDB64Json) async;
}
```

---

## 11. Package Dependencies

### 11.1 Dependency Graph

```
ksharks
├── rxp2_common
│   ├── rxp2_comms
│   │   └── rxp2_keychain
│   ├── rxp2_keychain
│   └── rxp2_apple_passkit
├── rxp2_rbase
├── rxp2_keychain
└── rxp2_apple_passkit
```

### 11.2 Key Dependencies

| Category | Package | Version | Purpose |
|----------|---------|---------|---------|
| **State** | flutter_bloc | ^9.0.0 | BLoC state management |
| **DI** | get_it | ^8.0.2 | Dependency injection |
| **Firebase** | firebase_core | ^3.8.0 | Firebase SDK |
| | firebase_messaging | ^15.1.6 | Push notifications |
| | firebase_analytics | ^11.3.0 | Analytics |
| | firebase_crashlytics | ^4.1.0 | Crash reporting |
| **Database** | drift | ^2.17.0 | SQLite ORM |
| **Network** | dio | ^5.7.0 | HTTP client |
| | http | ^1.6.0 | HTTP utilities |
| **UI** | flutter_svg | ^2.0.10 | SVG rendering |
| | carousel_slider | ^5.0.0 | Image carousel |
| | qr_flutter | ^4.1.0 | QR code generation |
| **Platform** | geolocator | ^13.0.2 | Location services |
| | local_auth | ^2.3.0 | Biometric auth |
| | permission_handler | ^11.3.1 | Permissions |
| | pay | ^2.0.0 | Apple/Google Pay |

---

## 12. Configuration Management

### 12.1 Environment Variables

```dart
// Available build-time variables
SYSTEM_ID          // System identifier (default: 'ksharks')
ENVIRONMENT        // Environment (dev/staging/prod)
FIREBASE_*         // Firebase configuration
APPLE_PAY_MERCHANT_ID
PAYMENT_GATEWAY
GP_GATEWAY_MERCHANT_ID
SYSTEM_NAME
```

### 12.2 Build Flavors

```bash
# Development
flutter run \
  --dart-define=ENVIRONMENT=dev \
  --dart-define=SYSTEM_ID=ksharks

# Staging
flutter run \
  --dart-define=ENVIRONMENT=staging \
  --dart-define=SYSTEM_ID=ksharks

# Production
flutter build apk \
  --dart-define=ENVIRONMENT=prod \
  --dart-define=SYSTEM_ID=ksharks
```

### 12.3 Firebase Configuration

```dart
class FirebaseConfig {
  static const String androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
    defaultValue: 'AIzaSy...',
  );
  
  static const String iosApiKey = String.fromEnvironment(
    'FIREBASE_IOS_API_KEY',
    defaultValue: 'AIzaSy...',
  );
  
  // Additional Firebase settings...
}
```

---

## Summary

The RXPATRON 2.0 codebase demonstrates a well-organized Flutter application with:

1. ✅ **Clean Architecture** with proper layer separation
2. ✅ **BLoC Pattern** for predictable state management
3. ✅ **Dependency Injection** via GetIt
4. ✅ **Modular Package Structure** for code reusability
5. ✅ **Secure Storage** through platform-native keychains
6. ✅ **Certificate Pinning** for network security
7. ✅ **Environment Configuration** for multi-environment builds
8. ✅ **Drift Database** for type-safe local storage
9. ✅ **Firebase Integration** for analytics and crash reporting
10. ✅ **Deep Linking Support** with deferred data handling

---

**Document Version:** 1.0  
**Last Updated:** December 16, 2025  
**Next Review:** Recommended in 30 days

