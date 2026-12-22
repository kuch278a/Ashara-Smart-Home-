import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';
import 'package:smart_life_app/domain/models/scene_model.dart';
import 'package:smart_life_app/presentation/providers/device_provider.dart';

class ScenesScreen extends ConsumerWidget {
  const ScenesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scenes = <SceneModel>[
      SceneModel(
        id: 'scene_1',
        name: 'Good Morning',
        icon: Icons.wb_sunny,
        type: SceneType.tapToRun,
        status: SceneStatus.active,
        actions: [],
      ),
      SceneModel(
        id: 'scene_2',
        name: 'Good Night',
        icon: Icons.nightlight_round,
        type: SceneType.tapToRun,
        status: SceneStatus.active,
        actions: [],
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scenes & Routines'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () {}),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: scenes.length,
        itemBuilder: (context, index) {
          final scene = scenes[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primary.withValues( alpha: 0.1),
                child: Icon(scene.icon, color: AppTheme.primary),
              ),
              title: Text(scene.name),
              subtitle: Text(scene.type == SceneType.tapToRun ? 'Tap-to-Run' : 'Automation'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: scene.status == SceneStatus.active,
                    onChanged: (_) {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.play_circle, color: AppTheme.primary),
                    onPressed: () => ref.read(iotRepositoryProvider).executeScene(scene.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
