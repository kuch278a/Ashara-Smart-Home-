import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_life_app/core/constants/route_names.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';
import 'package:smart_life_app/data/repositories/iot_repo_impl.dart';
import 'package:smart_life_app/domain/models/smart_device.dart';
import 'package:smart_life_app/presentation/providers/device_provider.dart';
import 'package:smart_life_app/presentation/providers/home_provider.dart';
import 'package:smart_life_app/presentation/widgets/device_card.dart';
import 'package:smart_life_app/presentation/widgets/offline_banner.dart';
import 'package:smart_life_app/presentation/widgets/room_tab_bar.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeProvider);
    final deviceState = ref.watch(deviceProvider);
    final activeHome = homeState.activeHome;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Smart Home'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => context.go(AppRoutes.addDevice)),
          IconButton(icon: const Icon(Icons.scenes), onPressed: () => context.go(AppRoutes.scenes)),
        ],
      ),
      body: Column(
        children: [
          if (homeState.isLoading)
            const LinearProgressIndicator(),
          OfflineBanner(),
          if (activeHome != null) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Text('Home', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  RoomTabBar(
                    rooms: activeHome.rooms,
                    onRoomSelected: (roomId) => ref.read(homeProvider.notifier).selectRoom(roomId),
                    selectedRoomId: homeState.selectedRoomId,
                  ),
                ],
              ),
            ),
          ],
          Expanded(
            child: deviceState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : deviceState.devices.isEmpty
                    ? const Center(child: Text('No devices found'))
                    : RefreshIndicator(
                        onRefresh: () async =>
                            ref.read(deviceProvider.notifier).refresh(
                              homeId: activeHome?.id,
                              roomId: homeState.selectedRoomId,
                            ),
                        child: GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.82,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: deviceState.devices.length,
                          itemBuilder: (context, index) {
                            final device = deviceState.devices[index];
                            return DeviceCard(
                              device: device,
                              isOn: deviceState.optimisticSwitches[device.id] ?? false,
                              onToggle: () =>
                                  ref.read(deviceProvider.notifier).toggle(device.id),
                              onTap: () => context.push(
                                '${AppRoutes.lightControl}?deviceId=${device.id}',
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
