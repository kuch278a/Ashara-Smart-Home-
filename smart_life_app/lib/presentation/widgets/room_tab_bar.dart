import 'package:material_ui/material_ui.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';
import 'package:smart_life_app/domain/models/room_model.dart';

class RoomTabBar extends StatelessWidget {
  final List<RoomModel> rooms;
  final ValueChanged<String?> onRoomSelected;
  final String? selectedRoomId;

  const RoomTabBar({
    super.key,
    required this.rooms,
    required this.onRoomSelected,
    this.selectedRoomId,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          final isSelected = selectedRoomId == room.id;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(room.name),
              selected: isSelected,
              onSelected: (_) => onRoomSelected(room.id),
              backgroundColor: Colors.white,
              selectedColor: AppTheme.primary.withValues(alpha: 0.15),
              checkmarkColor: AppTheme.primary,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.primary : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }
}
