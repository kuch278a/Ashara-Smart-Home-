import 'package:smart_life_app/domain/models/room_model.dart';

class HomeModel {
  final String id;
  final String name;
  final String? location;
  final List<RoomModel> rooms;

  HomeModel({
    required this.id,
    required this.name,
    this.location,
    this.rooms = const [],
  });

  factory HomeModel.fromJson(Map<String, dynamic> json) {
    return HomeModel(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String?,
      rooms: (json['rooms'] as List<dynamic>?)
          ?.map((e) => RoomModel.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'rooms': rooms.map((e) => e.toJson()).toList(),
    };
  }

  HomeModel copyWith({
    String? id,
    String? name,
    String? location,
    List<RoomModel>? rooms,
  }) {
    return HomeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      rooms: rooms ?? this.rooms,
    );
  }
}
