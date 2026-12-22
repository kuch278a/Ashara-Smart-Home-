
enum DeviceType {
  light,
  thermostat,
  switch_,
  sensor,
  curtain,
  unknown,
}

enum DeviceStatus {
  online,
  offline,
  unknown,
}

enum DpType {
  bool,
  enum_,
  value,
  string,
  bitmap,
}

class SmartDevice {
  final String id;
  final String name;
  final String productId;
  final String productName;
  final String category;
  final DeviceType type;
  final DeviceStatus status;
  final String? homeId;
  final String? roomId;
  final String? ip;
  final String? localKey;
  final String? mac;
  final String? uuid;
  final DateTime? onlineTime;
  final Map<String, dynamic> dps;
  final Map<String, DpType> dpSchema;

  SmartDevice({
    required this.id,
    required this.name,
    required this.productId,
    required this.productName,
    required this.category,
    required this.type,
    required this.status,
    this.homeId,
    this.roomId,
    this.ip,
    this.localKey,
    this.mac,
    this.uuid,
    this.onlineTime,
    this.dps = const {},
    this.dpSchema = const {},
  });

  factory SmartDevice.fromJson(Map<String, dynamic> json) {
    return SmartDevice(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      productId: json['product_id'] as String? ?? '',
      productName: json['product_name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      type: _parseType(json['category'] as String?),
      status: _parseStatus(json['online'] as bool?),
      homeId: json['home_id'] as String?,
      roomId: json['room_id'] as String?,
      ip: json['ip'] as String?,
      localKey: json['local_key'] as String?,
      mac: json['mac'] as String?,
      uuid: json['uuid'] as String?,
      onlineTime: json['online_time'] != null
          ? DateTime.tryParse(json['online_time'] as String)
          : null,
      dps: Map<String, dynamic>.from(json['dps'] as Map? ?? {}),
      dpSchema: {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'product_id': productId,
      'product_name': productName,
      'category': category,
      'online': status == DeviceStatus.online,
      'home_id': homeId,
      'room_id': roomId,
      'ip': ip,
      'local_key': localKey,
      'mac': mac,
      'uuid': uuid,
      'online_time': onlineTime?.toIso8601String(),
      'dps': dps,
    };
  }

  SmartDevice copyWith({
    String? id,
    String? name,
    String? productId,
    String? productName,
    String? category,
    DeviceType? type,
    DeviceStatus? status,
    String? homeId,
    String? roomId,
    String? ip,
    String? localKey,
    String? mac,
    String? uuid,
    DateTime? onlineTime,
    Map<String, dynamic>? dps,
    Map<String, DpType>? dpSchema,
  }) {
    return SmartDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      category: category ?? this.category,
      type: type ?? this.type,
      status: status ?? this.status,
      homeId: homeId ?? this.homeId,
      roomId: roomId ?? this.roomId,
      ip: ip ?? this.ip,
      localKey: localKey ?? this.localKey,
      mac: mac ?? this.mac,
      uuid: uuid ?? this.uuid,
      onlineTime: onlineTime ?? this.onlineTime,
      dps: dps ?? this.dps,
      dpSchema: dpSchema ?? this.dpSchema,
    );
  }

  dynamic getDp(String code) => dps[code];

  bool get isOnline => status == DeviceStatus.online;

  bool get isSwitchOn {
    final v = dps[AppConstantsDp.switchCode];
    if (v is bool) return v;
    if (v is String) return v == 'true' || v == '1';
    if (v is num) return v != 0;
    return false;
  }

  int? get brightness {
    final v = dps[AppConstantsDp.brightnessCode];
    return v is num ? v.toInt() : null;
  }

  int? get targetTemperature {
    final v = dps[AppConstantsDp.tempSetCode];
    return v is num ? v.toInt() : null;
  }

  int? get currentTemperature {
    final v = dps[AppConstantsDp.tempCurrentCode];
    return v is num ? v.toInt() : null;
  }

  String? get mode {
    final v = dps[AppConstantsDp.modeCode];
    return v is String ? v : (v != null ? v.toString() : null);
  }

  static DeviceType _parseType(String? category) {
    switch (category) {
      case 'dj': return DeviceType.light;
      case 'wk': return DeviceType.thermostat;
      case 'cz': return DeviceType.switch_;
      case 'cs': return DeviceType.sensor;
      case 'qc': return DeviceType.curtain;
      default: return DeviceType.unknown;
    }
  }

  static DeviceStatus _parseStatus(bool? online) {
    if (online == true) return DeviceStatus.online;
    if (online == false) return DeviceStatus.offline;
    return DeviceStatus.unknown;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SmartDevice && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class AppConstantsDp {
  AppConstantsDp._();
  static const String switchCode = 'switch_1';
  static const String brightnessCode = 'bright_value';
  static const String colorCode = 'colour_data';
  static const String tempCurrentCode = 'temp_current';
  static const String tempSetCode = 'temp_set';
  static const String modeCode = 'mode';
}

extension DpExtensions on SmartDevice {
  bool get isLight => type == DeviceType.light;
  bool get isThermostat => type == DeviceType.thermostat;
  bool get isSwitch => type == DeviceType.switch_;
}
