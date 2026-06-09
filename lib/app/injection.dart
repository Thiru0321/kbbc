import 'package:kbbc/app_imports.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:kbbc/app/services/navigation_service.dart';
import 'package:kbbc/app/services/refresh_service.dart';
import 'package:kbbc/app/services/secure_storage_service.dart';
import 'package:kbbc/app/utils/error_handler.dart';

final locator = GetIt.instance;

Future<void> init() async {
  locator.registerLazySingleton(() => http.Client());

  //1.Device Config - 802 Command call
  Map<String, dynamic> deviceConfigRequestData = {
    'appSpecificVersion': await RXP2AppSpecific.getAppSpecificVersion(),
    'appSpecificBuild': await RXP2AppSpecific.getAppSpecificBuild(),
    'appSystemID': Constant.systemID,
    'deviceType': 'RXMEMBER',
    'skinType': await RXP2AppSpecific.getSkinType(),
  };

  locator.registerLazySingleton(() => GetDeviceConfig(
      repository: locator(), inputData: deviceConfigRequestData));
  locator.registerFactory(() => DeviceConfigBloc(locator()));
  locator.registerLazySingleton<DeviceConfigRepository>(
      () => DeviceConfigRepositoryImpl(deviceconfigDataSource: locator()));

  if (kDebugMode) {
    debugPrint('deviceConfigRequestData $deviceConfigRequestData');
  }

//2. 502 Command Call - item

  locator.registerLazySingleton(
      () => GetItem(repository: locator(), inputData: {}));
  locator.registerFactory(() => ItemBloc(locator()));
  locator.registerLazySingleton<ItemRepository>(
      () => ItemRepositoryImpl(itemDataSource: locator()));
  locator.registerLazySingleton<ItemDataSource>(
      () => ItemDataSourceImpl(client: locator()));

  //3. 502 Command Call - Giftshop

  // Core Services - Singletons
  locator.registerLazySingleton<AppState>(() => AppState.instance);
  locator.registerLazySingleton<NavigationService>(() => NavigationService());
  locator.registerLazySingleton<RefreshService>(() => RefreshService());
  locator.registerLazySingleton<SecureStorageService>(
      () => SecureStorageService());
  locator.registerLazySingleton<ErrorHandler>(() => ErrorHandler());
}
