import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_life_app/core/services/permission_service.dart';
import 'package:smart_life_app/data/repositories/iot_repo_impl.dart';
import 'package:smart_life_app/presentation/providers/device_provider.dart';

class PairingState {
  final bool isPairing;
  final bool isScanning;
  final int selectedTab;
  final List<String> discoveredDevices;
  final String? error;
  final double progress;

  const PairingState({
    this.isPairing = false,
    this.isScanning = false,
    this.selectedTab = 0,
    this.discoveredDevices = const [],
    this.error,
    this.progress = 0.0,
  });

  PairingState copyWith({
    bool? isPairing,
    bool? isScanning,
    int? selectedTab,
    List<String>? discoveredDevices,
    String? error,
    double? progress,
  }) {
    return PairingState(
      isPairing: isPairing ?? this.isPairing,
      isScanning: isScanning ?? this.isScanning,
      selectedTab: selectedTab ?? this.selectedTab,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      error: error,
      progress: progress ?? this.progress,
    );
  }

  PairingState selectTab(int index) => copyWith(selectedTab: index);
}

class PairingNotifier extends StateNotifier<PairingState> {
  final IotRepoImpl _repo;
  Timer? _scanTimer;

  PairingNotifier(this._repo) : super(const PairingState());

  Future<void> requestPermissions() async {
    final service = PermissionService.instance;
    await service.requestAll();
  }

  Future<void> startScan() async {
    state = state.copyWith(isScanning: true, error: null, discoveredDevices: []);
    await Future.delayed(const Duration(seconds: 1));
    final found = ['BLE_Bulb_001', 'Tuya_ESP32_42', 'Smart_Plug_09'];
    state = state.copyWith(isScanning: false, discoveredDevices: found);
  }

  Future<void> pairWiFi({
    required String ssid,
    required String password,
    required String token,
  }) async {
    state = state.copyWith(isPairing: true, error: null, progress: 0.0);
    try {
      await _repo.pairDevice(ssid: ssid, password: password, token: token);
      for (var i = 0; i <= 100; i += 20) {
        state = state.copyWith(progress: i / 100);
        await Future.delayed(const Duration(milliseconds: 400));
      }
      state = state.copyWith(isPairing: false, progress: 1.0);
    } catch (e) {
      state = state.copyWith(isPairing: false, error: e.toString());
    }
  }

  Future<void> pairBle(String token) async {
    state = state.copyWith(isPairing: true, error: null, progress: 0.0);
    try {
      await Future.delayed(const Duration(seconds: 2));
      state = state.copyWith(isPairing: false, progress: 1.0);
    } catch (e) {
      state = state.copyWith(isPairing: false, error: e.toString());
    }
  }

  void selectTab(int index) {
    state = state.selectTab(index);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    super.dispose();
  }
}

final pairingProvider = StateNotifierProvider<PairingNotifier, PairingState>((ref) {
  final repo = ref.watch(iotRepositoryProvider);
  return PairingNotifier(repo);
});
