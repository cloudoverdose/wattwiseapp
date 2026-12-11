import '../core/defaults.dart';
import '../data/app_database.dart';
import '../models/cost_method.dart';
import '../models/member.dart';
import '../models/user.dart';
import '../repositories/audit_repository.dart';
import '../repositories/device_repository.dart';
import '../repositories/in_memory_device_repository.dart';
import '../repositories/in_memory_settings_repository.dart';
import '../repositories/settings_repository.dart';
import '../repositories/sqlite_audit_repository.dart';
import '../repositories/sqlite_device_repository.dart';
import '../repositories/sqlite_settings_repository.dart';
import '../repositories/sqlite_user_repository.dart';
import '../services/audit_service.dart';
import '../services/auth_service.dart';
import '../services/block_rate_cost_strategy.dart';
import '../services/cost_strategy.dart';
import '../services/device_service.dart';
import '../services/electricity_calculator.dart';
import '../services/flat_rate_cost_strategy.dart';
import '../services/scheduler_service.dart';
import '../services/settings_service.dart';
import '../services/sha256_password_hasher.dart';
import '../services/waste_detector.dart';
import '../services/what_if_simulator.dart';

class AppContainer {
  final User user;
  final DeviceRepository _deviceRepository;
  final AuditRepository? _auditRepository;
  final DeviceService deviceService;
  final SettingsService settingsService;
  final SchedulerService schedulerService;

  late ElectricityCalculator calculator;
  late AuditService auditService;
  late WhatIfSimulator whatIfSimulator;

  AppContainer._(
    this._auditRepository, {
    required this.user,
    required DeviceRepository deviceRepository,
    required SettingsRepository settingsRepository,
    required double tariff,
    required CostMethod costMethod,
  })  : _deviceRepository = deviceRepository,
        deviceService = DeviceService(deviceRepository),
        settingsService = SettingsService(settingsRepository),
        schedulerService = const SchedulerService() {
    reconfigure(tariff, costMethod);
  }

  factory AppContainer.forUser(
    User user, {
    AppDatabase? database,
    double tariff = defaultTariffPerKwh,
    CostMethod costMethod = CostMethod.flat,
  }) {
    if (user is Member) {
      final db = database ?? AppDatabase();
      return AppContainer._(
        SqliteAuditRepository(user.id, db),
        user: user,
        deviceRepository: SqliteDeviceRepository(user.id, db),
        settingsRepository: SqliteSettingsRepository(user.id, db),
        tariff: tariff,
        costMethod: costMethod,
      );
    }
    return AppContainer._(
      null,
      user: user,
      deviceRepository: InMemoryDeviceRepository(),
      settingsRepository: InMemorySettingsRepository(),
      tariff: tariff,
      costMethod: costMethod,
    );
  }

  static AuthService createAuthService([AppDatabase? database]) => AuthService(
        SqliteUserRepository(database),
        Sha256PasswordHasher(),
      );

  void reconfigure(double tariff, CostMethod method) {
    final CostStrategy strategy;
    switch (method) {
      case CostMethod.flat:
        strategy = FlatRateCostStrategy(tariff);
      case CostMethod.progressive:
        strategy = BlockRateCostStrategy(tariff);
    }
    calculator = ElectricityCalculator(strategy);
    auditService = AuditService(
      calculator,
      const WasteDetector(),
      _deviceRepository,
      _auditRepository,
    );
    whatIfSimulator = WhatIfSimulator(calculator);
  }
}
