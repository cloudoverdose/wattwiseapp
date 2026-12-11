import 'package:material_ui/material_ui.dart';

import '../core/defaults.dart';
import '../data/app_database.dart';
import '../l10n/app_language.dart';
import '../l10n/app_strings.dart';
import '../models/audit_report.dart';
import '../models/audit_snapshot.dart';
import '../models/cost_method.dart';
import '../models/device.dart';
import '../models/device_type.dart';
import '../models/household.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/scenario.dart';
import '../services/schedule_suggestion.dart';
import '../services/what_if_result.dart';
import 'app_container.dart';

class AppState extends ChangeNotifier {
  final AuthService _authService;
  final AppDatabase? _database;

  User? _currentUser;
  AppContainer? _container;
  double _tariff = defaultTariffPerKwh;
  CostMethod _costMethod = CostMethod.flat;
  AppLanguage _language = AppLanguage.en;
  AppStrings _strings = AppStrings.of(AppLanguage.en);
  ThemeMode _themeMode = ThemeMode.system;
  List<Device> _devices = const [];
  AuditReport? _lastReport;
  AuditSnapshot? _lastSnapshot;
  bool _isLoading = false;

  AppState({
    AuthService? authService,
    AppDatabase? database,
  })  : _database = database,
        _authService =
            authService ?? AppContainer.createAuthService(database);

  User? get currentUser => _currentUser;
  AppContainer? get container => _container;
  double get tariff => _tariff;
  CostMethod get costMethod => _costMethod;
  AppLanguage get language => _language;
  AppStrings get strings => _strings;
  ThemeMode get themeMode => _themeMode;
  Locale get locale => Locale(_language.name);
  List<Device> get devices => _devices;
  AuditReport? get lastReport => _lastReport;
  AuditSnapshot? get lastSnapshot => _lastSnapshot;
  bool get isLoading => _isLoading;

  List<ScheduleSuggestion> get scheduleSuggestions {
    final active = _container;
    if (active == null || _devices.isEmpty) return const [];
    return active.schedulerService.suggest(Household(_devices), _strings);
  }

  WhatIfResult? simulate(Scenario scenario) {
    final active = _container;
    if (active == null || _devices.isEmpty) return null;
    return active.whatIfSimulator.simulate(Household(_devices), scenario);
  }

  void setLanguage(AppLanguage language) {
    if (_language == language) return;
    _language = language;
    _strings = AppStrings.of(language);
    notifyListeners();
  }

  void toggleTheme(Brightness currentBrightness) {
    _themeMode =
        currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _runLoading(() async {
      final member = await _authService.login(email: email, password: password);
      await _activateUser(member);
    });
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _runLoading(() async {
      final member = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      await _activateUser(member);
    });
  }

  Future<void> continueAsGuest() async {
    await _runLoading(() async {
      await _activateUser(_authService.continueAsGuest());
    });
  }

  Future<void> signInWithUser(User user) async {
    await _runLoading(() => _activateUser(user));
  }

  Future<void> refreshData() async {
    final active = _container;
    if (active == null) return;
    _devices = List.unmodifiable(await active.deviceService.getAll());
    _lastReport = await active.auditService.buildReport();
    _lastSnapshot = await active.auditService.lastSnapshot();
    notifyListeners();
  }

  Future<void> setTariff(double value) async {
    final active = _container;
    if (active == null) return;
    await active.settingsService.setTariff(value);
    _tariff = value;
    active.reconfigure(_tariff, _costMethod);
    _lastReport = await active.auditService.buildReport();
    notifyListeners();
  }

  Future<void> setCostMethod(CostMethod method) async {
    final active = _container;
    if (active == null) return;
    _costMethod = method;
    active.reconfigure(_tariff, _costMethod);
    _lastReport = await active.auditService.buildReport();
    notifyListeners();
  }

  Future<void> saveAudit() async {
    final active = _container;
    final report = _lastReport;
    if (active == null || report == null) return;
    await active.auditService.saveReport(report);
    _lastSnapshot = await active.auditService.lastSnapshot();
    notifyListeners();
  }

  Future<void> addDevice({
    required DeviceType type,
    required String name,
    required double watt,
    required double hoursPerDay,
    required int daysPerMonth,
  }) async {
    final active = _container;
    if (active == null) return;
    await active.deviceService.add(
      type: type,
      name: name,
      watt: watt,
      hoursPerDay: hoursPerDay,
      daysPerMonth: daysPerMonth,
    );
    await refreshData();
  }

  Future<void> updateDevice({
    required int id,
    required DeviceType type,
    required String name,
    required double watt,
    required double hoursPerDay,
    required int daysPerMonth,
  }) async {
    final active = _container;
    if (active == null) return;
    await active.deviceService.update(
      id: id,
      type: type,
      name: name,
      watt: watt,
      hoursPerDay: hoursPerDay,
      daysPerMonth: daysPerMonth,
    );
    await refreshData();
  }

  Future<void> deleteDevice(int id) async {
    final active = _container;
    if (active == null) return;
    await active.deviceService.delete(id);
    await refreshData();
  }

  Future<void> loadSampleDevices() async {
    final active = _container;
    if (active == null) return;
    await active.deviceService.loadSample(_strings);
    await refreshData();
  }

  void signOut() {
    _currentUser = null;
    _container = null;
    _tariff = defaultTariffPerKwh;
    _costMethod = CostMethod.flat;
    _devices = const [];
    _lastReport = null;
    _lastSnapshot = null;
    notifyListeners();
  }

  Future<void> _activateUser(User user) async {
    final nextContainer = AppContainer.forUser(user, database: _database);
    final savedTariff = await nextContainer.settingsService.getTariff();
    _currentUser = user;
    _container = nextContainer;
    _costMethod = CostMethod.flat;
    _tariff = savedTariff;
    nextContainer.reconfigure(_tariff, _costMethod);
    await refreshData();
  }

  Future<void> _runLoading(Future<void> Function() action) async {
    _isLoading = true;
    notifyListeners();
    try {
      await action();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
