import 'package:material_ui/material_ui.dart';

enum SceneType {
  tapToRun,
  automation,
}

enum SceneStatus {
  active,
  inactive,
}

class SceneAction {
  final String type;
  final String deviceId;
  final String dpCode;
  final dynamic dpValue;
  final int? delayMs;

  SceneAction({
    required this.type,
    required this.deviceId,
    required this.dpCode,
    required this.dpValue,
    this.delayMs,
  });

  factory SceneAction.fromJson(Map<String, dynamic> json) {
    return SceneAction(
      type: json['type'] as String,
      deviceId: json['device_id'] as String,
      dpCode: json['dp_code'] as String,
      dpValue: json['dp_value'],
      delayMs: json['delay_ms'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'device_id': deviceId,
      'dp_code': dpCode,
      'dp_value': dpValue,
      'delay_ms': delayMs,
    };
  }
}

class SceneModel {
  final String id;
  final String name;
  final IconData? icon;
  final SceneType type;
  final SceneStatus status;
  final List<SceneAction> actions;
  final String? homeId;
  final String? roomId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SceneModel({
    required this.id,
    required this.name,
    this.icon,
    required this.type,
    required this.status,
    this.actions = const [],
    this.homeId,
    this.roomId,
    this.createdAt,
    this.updatedAt,
  });

  factory SceneModel.fromJson(Map<String, dynamic> json) {
    return SceneModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: null,
      type: SceneType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => SceneType.tapToRun,
      ),
      status: SceneStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => SceneStatus.active,
      ),
      actions: (json['actions'] as List<dynamic>?)
          ?.map((e) => SceneAction.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      homeId: json['home_id'] as String?,
      roomId: json['room_id'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': null,
      'type': type.name,
      'status': status.name,
      'actions': actions.map((e) => e.toJson()).toList(),
      'home_id': homeId,
      'room_id': roomId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  SceneModel copyWith({
    String? id,
    String? name,
    IconData? icon,
    SceneType? type,
    SceneStatus? status,
    List<SceneAction>? actions,
    String? homeId,
    String? roomId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SceneModel(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      status: status ?? this.status,
      actions: actions ?? this.actions,
      homeId: homeId ?? this.homeId,
      roomId: roomId ?? this.roomId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
