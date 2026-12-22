import 'dart:async';
import 'dart:convert';

import 'package:smart_life_app/core/errors/failures.dart';
import 'package:smart_life_app/core/services/local_storage.dart';
import 'package:smart_life_app/data/datasources/tuya_channel.dart';
import 'package:smart_life_app/domain/models/home_model.dart';
import 'package:smart_life_app/domain/models/room_model.dart';
import 'package:smart_life_app/domain/models/smart_device.dart';
import 'package:smart_life_app/domain/models/scene_model.dart';
import 'package:smart_life_app/domain/repositories/iot_repository.dart';

class IotRepoImpl implements IotRepository {
  final TuyaChannel _tuya = TuyaChannel.instance;
  final LocalStorage _storage = LocalStorage.instance;

  static const String _cacheKey = 'cached_devices';

  StreamController<List<SmartDevice>>? _devicesController;
  final Map<String, StreamController<SmartDevice?>> _deviceControllers = {};

  @override
  Future<List<HomeModel>> fetchHomes() async {
    try {
      final devices = await _tuya.fetchDevices();
      final homes = <String, HomeModel>{};
      for (final d in devices) {
        if (d.homeId == null) continue;
        homes.putIfAbsent(
          d.homeId!,
          () => HomeModel(id: d.homeId!, name: 'Home ${d.homeId!}'),
        );
        homes[d.homeId!] = homes[d.homeId!]!.copyWith(
          rooms: [..._mergeRooms(homes[d.homeId!]?.rooms, d)],
        );
      }
      return homes.values.toList();
    } on Failure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(message: 'Failed to fetch homes: $e', error: e);
    }
  }

  List<RoomModel> _mergeRooms(List<RoomModel>? existing, SmartDevice d) {
    final list = existing ?? [];
    final roomId = d.roomId;
    if (roomId != null && !list.any((r) => r.id == roomId)) {
      list.add(RoomModel(id: roomId, name: 'Room $roomId', deviceIds: [d.id]));
    } else if (roomId != null) {
      final idx = list.indexWhere((r) => r.id == roomId);
      if (idx != -1) {
        list[idx] = list[idx].copyWith(
          deviceIds: [...list[idx].deviceIds, d.id].toSet().toList(),
        );
      }
    }
    return list;
  }

  @override
  Future<HomeModel> getHome(String homeId) async {
    final homes = await fetchHomes();
    final home = homes.firstWhere(
      (h) => h.id == homeId,
      orElse: () => HomeModel(id: homeId, name: 'Home $homeId'),
    );
    return home;
  }

  @override
  Future<List<SmartDevice>> fetchDevices({String? homeId, String? roomId}) async {
    try {
      final all = await _tuya.fetchDevices();
      var filtered = all;
      if (homeId != null) {
        filtered = filtered.where((d) => d.homeId == homeId).toList();
      }
      if (roomId != null) {
        filtered = filtered.where((d) => d.roomId == roomId).toList();
      }
      await _cacheDevices(filtered);
      return filtered;
    } on Failure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(message: 'Failed to fetch devices: $e', error: e);
    }
  }

  @override
  Future<SmartDevice?> getDevice(String deviceId) async {
    final cached = getCachedDevices().firstWhere(
      (d) => d.id == deviceId,
      orElse: () => SmartDevice(
        id: deviceId,
        name: '',
        productId: '',
        productName: '',
        category: '',
        type: DeviceType.unknown,
        status: DeviceStatus.unknown,
      ),
    );
    if (cached.name.isNotEmpty) return cached;
    try {
      final all = await _tuya.fetchDevices();
      return all.firstWhere((d) => d.id == deviceId);
    } on StateError {
      return null;
    } catch (e) {
      throw NetworkFailure(message: 'Failed to get device: $e', error: e);
    }
  }

  @override
  Future<void> setDeviceDp(String deviceId, String dpCode, dynamic value) async {
    try {
      await _tuya.sendCommand(deviceId, dpCode, value);
    } on Failure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(message: 'Failed to set DP $dpCode: $e', error: e);
    }
  }

  @override
  Future<void> toggleDevice(String deviceId) async {
    final device = await getDevice(deviceId);
    if (device == null) throw DeviceOfflineFailure(message: 'Device not found');
    await setDeviceDp(deviceId, AppConstantsDp.switchCode, !device.isSwitchOn);
  }

  @override
  Future<void> pairDevice({
    required String ssid,
    required String password,
    required String token,
    int timeoutSeconds = 100,
  }) async {
    try {
      await _tuya.startEZPairing(
        ssid: ssid,
        password: password,
        token: token,
        timeoutSeconds: timeoutSeconds,
      );
    } on Failure {
      rethrow;
    } catch (e) {
      throw PairingFailure(message: 'Pairing failed: $e', error: e);
    }
  }

  @override
  Future<void> unpairDevice(String deviceId) async {
    try {
      await _tuya.removeDevice(deviceId);
    } on Failure {
      rethrow;
    } catch (e) {
      throw NetworkFailure(message: 'Unpair failed: $e', error: e);
    }
  }

  @override
  Stream<List<SmartDevice>> watchDevices() {
    _devicesController ??= StreamController<List<SmartDevice>>.broadcast();
    _tuya.watchDeviceStatus().listen(
      (device) {
        final current = getCachedDevices();
        final idx = current.indexWhere((d) => d.id == device.id);
        if (idx != -1) {
          current[idx] = device;
        } else {
          current.add(device);
        }
        _devicesController?.add(List.from(current));
        _cacheDevices(current);
      },
      onError: (e) {},
    );
    return _devicesController!.stream;
  }

  @override
  Stream<SmartDevice?> watchDevice(String deviceId) {
    _deviceControllers.putIfAbsent(deviceId, () => StreamController<SmartDevice?>.broadcast());
    final controller = _deviceControllers[deviceId]!;
    watchDevices().listen((devices) {
      controller.add(devices.firstWhere((d) => d.id == deviceId, orElse: () => SmartDevice(
        id: deviceId,
        name: '',
        productId: '',
        productName: '',
        category: '',
        type: DeviceType.unknown,
        status: DeviceStatus.unknown,
      )));
    });
    return controller.stream;
  }

  @override
  Future<List<SceneModel>> fetchScenes() async {
    try {
      final raw = _storage.getString('scenes_$_cacheKey');
      if (raw == null) return [];
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => SceneModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    } catch (e) {
      throw StorageFailure(message: 'Failed to fetch scenes: $e', error: e);
    }
  }

  @override
  Future<void> executeScene(String sceneId) async {
    final scenes = await fetchScenes();
    final scene = scenes.firstWhere((s) => s.id == sceneId, orElse: () => throw StateError('Scene not found'));
    for (final action in scene.actions) {
      await setDeviceDp(action.deviceId, action.dpCode, action.dpValue);
      if (action.delayMs != null && action.delayMs! > 0) {
        await Future.delayed(Duration(milliseconds: action.delayMs!));
      }
    }
  }

  @override
  Future<void> cacheDevicesOffline(List<SmartDevice> devices) async {
    await _cacheDevices(devices);
  }

  @override
  List<SmartDevice> getCachedDevices() {
    final raw = _storage.getString(_cacheKey);
    if (raw == null) return [];
    try {
      final list = (jsonDecode(raw) as List<dynamic>)
          .map((e) => SmartDevice.fromJson(e as Map<String, dynamic>))
          .toList();
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<void> _cacheDevices(List<SmartDevice> devices) async {
    await _storage.setString(
      _cacheKey,
      jsonEncode(devices.map((d) => d.toJson()).toList()),
    );
  }
}
