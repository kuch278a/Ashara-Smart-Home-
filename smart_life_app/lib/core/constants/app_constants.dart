class AppConstants {
  AppConstants._();

  /// Tuya IoT Cloud credentials — replace with your own AppKey/AppSecret.
  static const String tuyaAppKey = 'YOUR_TUYA_APP_KEY';
  static const String tuyaAppSecret = 'YOUR_TUYA_APP_SECRET';
  static const String tuyaApiEndpoint = 'https://openapi.tuyaus.com';
  static const String tuyaMqttHost = 'mqtt.tuyaus.com';

  /// Data Point (DP) codes used across device types.
  static const String dpSwitch = 'switch_1';
  static const String dpBrightness = 'bright_value';
  static const String dpColor = 'colour_data';
  static const String dpTempCurrent = 'temp_current';
  static const String dpTempSet = 'temp_set';
  static const String dpMode = 'mode';

  /// Scene / tap-to-run action types.
  static const String sceneActionDevice = 'device';
  static const String sceneActionDelay = 'delay';
}

class ApiEndpoints {
  ApiEndpoints._();
  static const String login = '/v1.0/iot-03/authorizations';
  static const String devices = '/v1.0/iot-03/devices';
  static const String deviceDetail = '/v1.0/iot-03/devices/{device_id}';
  static const String commands = '/v1.0/iot-03/devices/{device_id}/commands';
  static const String homes = '/v1.0/homes';
  static const String rooms = '/v1.0/homes/{home_id}/rooms';
}
