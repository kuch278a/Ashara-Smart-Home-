import 'dart:async';

import 'package:flutter/services.dart';
import 'package:smart_life_app/core/errors/failures.dart';
import 'package:smart_life_app/domain/models/smart_device.dart';

class TuyaChannel {
  TuyaChannel._();
  static TuyaChannel get instance => TuyaChannel._();

  static const MethodChannel _channel = MethodChannel('smart_life_app/tuya');
  static const EventChannel _eventChannel =
      EventChannel('smart_life_app/tuya/events');

  Stream<SmartDevice>? _deviceStream;

  /// Initialize the native Tuya SDK with AppKey/AppSecret.
  Future<void> init({
    required String appKey,
    required String appSecret,
    required String endpoint,
  }) async {
    try {
      await _channel.invokeMethod('init', {
        'appKey': appKey,
        'appSecret': appSecret,
        'endpoint': endpoint,
      });
    } on PlatformException catch (e) {
      throw NetworkFailure(
        message: 'Tuya SDK init failed: ${e.message}',
        error: e,
      );
    }
  }

  /// Log in with email/password via native SDK.
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    required String countryCode,
  }) async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'login',
        {
          'username': username,
          'password': password,
          'countryCode': countryCode,
        },
      );
      return Map<String, dynamic>.from(result ?? {});
    } on PlatformException catch (e) {
      throw AuthFailure(
        message: 'Tuya login failed: ${e.message}',
        error: e,
      );
    }
  }

  /// Fetch the device list from the native SDK.
  Future<List<SmartDevice>> fetchDevices() async {
    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getDevices');
      final list = result ?? [];
      return list
          .map((e) => SmartDevice.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on PlatformException catch (e) {
      throw NetworkFailure(
        message: 'Failed to fetch devices: ${e.message}',
        error: e,
      );
    }
  }

  /// Send a DP command to a device via the native SDK.
  Future<void> sendCommand(String deviceId, String dpCode, dynamic value) async {
    try {
      await _channel.invokeMethod('sendCommand', {
        'deviceId': deviceId,
        'dpCode': dpCode,
        'dpValue': value,
      });
    } on PlatformException catch (e) {
      throw NetworkFailure(
        message: 'Command failed ($dpCode): ${e.message}',
        error: e,
      );
    }
  }

  /// Pair a Wi-Fi (EZ) device.
  Future<void> startEZPairing({
    required String ssid,
    required String password,
    required String token,
    required int timeoutSeconds,
  }) async {
    try {
      await _channel.invokeMethod('startEZPairing', {
        'ssid': ssid,
        'password': password,
        'token': token,
        'timeout': timeoutSeconds,
      });
    } on PlatformException catch (e) {
      throw PairingFailure(
        message: 'EZ pairing failed: ${e.message}',
        error: e,
      );
    }
  }

  /// Pair a BLE device.
  Future<void> startBlePairing({
    required String token,
    required int timeoutSeconds,
  }) async {
    try {
      await _channel.invokeMethod('startBlePairing', {
        'token': token,
        'timeout': timeoutSeconds,
      });
    } on PlatformException catch (e) {
      throw PairingFailure(
        message: 'BLE pairing failed: ${e.message}',
        error: e,
      );
    }
  }

  /// Unpair / remove a device.
  Future<void> removeDevice(String deviceId) async {
    try {
      await _channel.invokeMethod('removeDevice', {'deviceId': deviceId});
    } on PlatformException catch (e) {
      throw NetworkFailure(
        message: 'Remove device failed: ${e.message}',
        error: e,
      );
    }
  }

  /// Subscribe to real-time device status updates from the native SDK.
  Stream<SmartDevice> watchDeviceStatus() {
    _deviceStream ??= _eventChannel
        .receiveBroadcastStream()
        .map((event) {
          final map = Map<dynamic, dynamic>.from(event as Map);
          return SmartDevice.fromJson(
            Map<String, dynamic>.from(map.cast<String, dynamic>()),
          );
        })
        .handleError((e) {
          throw NetworkFailure(message: 'Device stream error: $e', error: e);
        });
    return _deviceStream!;
  }

  Future<void> dispose() async {
    _deviceStream = null;
  }
}
