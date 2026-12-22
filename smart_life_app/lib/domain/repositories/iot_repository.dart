import 'package:smart_life_app/domain/models/home_model.dart';
import 'package:smart_life_app/domain/models/smart_device.dart';
import 'package:smart_life_app/domain/models/scene_model.dart';

abstract class AuthRepository {
  Future<void> login(String email, String password);
  Future<void> register(String email, String password);
  Future<void> logout();
  Future<bool> isLoggedIn();
  String? getCurrentUserId();
  Stream<bool> get authStateStream;
}

abstract class IotRepository {
  Future<List<HomeModel>> fetchHomes();
  Future<HomeModel> getHome(String homeId);
  Future<List<SmartDevice>> fetchDevices({String? homeId, String? roomId});
  Future<SmartDevice?> getDevice(String deviceId);
  Future<void> setDeviceDp(String deviceId, String dpCode, dynamic value);
  Future<void> toggleDevice(String deviceId);
  Future<void> pairDevice({
    required String ssid,
    required String password,
    required String token,
    int timeoutSeconds = 100,
  });
  Future<void> unpairDevice(String deviceId);
  Stream<List<SmartDevice>> watchDevices();
  Stream<SmartDevice?> watchDevice(String deviceId);
  Future<List<SceneModel>> fetchScenes();
  Future<void> executeScene(String sceneId);
  Future<void> cacheDevicesOffline(List<SmartDevice> devices);
  List<SmartDevice> getCachedDevices();
}
