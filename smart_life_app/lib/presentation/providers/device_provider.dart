import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_life_app/data/repositories/iot_repo_impl.dart';
import 'package:smart_life_app/domain/models/smart_device.dart';

class DeviceState {
  final List<SmartDevice> devices;
  final bool isLoading;
  final String? error;
  final Map<String, bool> optimisticSwitches;

  const DeviceState({
    this.devices = const [],
    this.isLoading = false,
    this.error,
    this.optimisticSwitches = const {},
  });

  DeviceState copyWith({
    List<SmartDevice>? devices,
    bool? isLoading,
    String? error,
    Map<String, bool>? optimisticSwitches,
  }) {
    return DeviceState(
      devices: devices ?? this.devices,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      optimisticSwitches: optimisticSwitches ?? this.optimisticSwitches,
    );
  }
}

class DeviceNotifier extends StateNotifier<DeviceState> {
  final IotRepoImpl _repo;

  DeviceNotifier(this._repo) : super(const DeviceState()) {
    _load();
  }

  Future<void> _load({String? homeId, String? roomId}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final devices = await _repo.fetchDevices(homeId: homeId, roomId: roomId);
      final opts = {for (var d in devices) d.id: d.isSwitchOn};
      state = state.copyWith(
        devices: devices,
        isLoading: false,
        optimisticSwitches: opts,
      );
      _startWatch();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  void _startWatch() {
    _repo.watchDevices().listen((devices) {
      final opts = <String, bool>{};
      for (var d in devices) {
        opts[d.id] = d.isSwitchOn;
      }
      state = state.copyWith(devices: devices, optimisticSwitches: opts);
    });
  }

  void refresh({String? homeId, String? roomId}) {
    _load(homeId: homeId, roomId: roomId);
  }

  Future<void> toggle(String deviceId) async {
    final current = state.optimisticSwitches[deviceId] ?? false;
    state = state.copyWith(
      optimisticSwitches: {...state.optimisticSwitches, deviceId: !current},
    );
    try {
      await _repo.toggleDevice(deviceId);
    } catch (e) {
      state = state.copyWith(
        optimisticSwitches: {...state.optimisticSwitches, deviceId: current},
        error: e.toString(),
      );
    }
  }

  Future<void> setDp(String deviceId, String dpCode, dynamic value) async {
    try {
      await _repo.setDeviceDp(deviceId, dpCode, value);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  List<SmartDevice> devicesByType(DeviceType type) =>
      state.devices.where((d) => d.type == type).toList();
}

final iotRepositoryProvider = Provider<IotRepoImpl>((ref) => IotRepoImpl());

final deviceProvider = StateNotifierProvider<DeviceNotifier, DeviceState>((ref) {
  final repo = ref.watch(iotRepositoryProvider);
  return DeviceNotifier(repo);
});

final selectedDeviceProvider = StateProvider<SmartDevice?>((ref) => null);
