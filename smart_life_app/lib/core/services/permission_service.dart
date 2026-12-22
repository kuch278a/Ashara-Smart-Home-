import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  PermissionService._();
  static PermissionService get instance => PermissionService._();

  Future<bool> requestLocation() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  Future<bool> requestBluetooth() async {
    final status = await Permission.bluetooth.request();
    return status.isGranted;
  }

  Future<bool> requestBluetoothScan() async {
    final status = await Permission.bluetoothScan.request();
    return status.isGranted;
  }

  Future<bool> requestBluetoothConnect() async {
    final status = await Permission.bluetoothConnect.request();
    return status.isGranted;
  }

  Future<bool> requestWiFi() async {
    final status = await Permission.location.request();
    return status.isGranted;
  }

  Future<bool> requestAll() async {
    final statuses = await [
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ].request();
    return statuses.values.every((s) => s.isGranted);
  }

  Future<Map<Permission, PermissionStatus>> checkStatuses() async {
    final perms = [
      Permission.location,
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
    ];
    final statuses = await Future.wait(perms.map((p) => p.status));
    return Map.fromEntries(
      perms.asMap().entries.map((e) => MapEntry(e.value, statuses[e.key])),
    );
  }

  Future<bool> openAppSettings() => openAppSettings();
}
