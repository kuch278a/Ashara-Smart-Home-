import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_life_app/core/constants/app_constants.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';
import 'package:smart_life_app/presentation/providers/device_provider.dart';

class ThermostatControlSheet extends ConsumerWidget {
  const ThermostatControlSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceId = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thermostat'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Temperature', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                const Text('22°C', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
                Slider(
                  value: 22,
                  min: 16,
                  max: 30,
                  divisions: 14,
                  activeColor: AppTheme.primary,
                  onChanged: (v) {
                    if (deviceId != null) {
                      ref.read(deviceProvider.notifier).setDp(deviceId, AppConstants.dpTempSet, v.toInt());
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Text('Mode', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: ['heat', 'cool', 'auto', 'off'].map((mode) {
              return ChoiceChip(
                label: Text(mode.toUpperCase()),
                selected: mode == 'heat',
                onSelected: (_) {
                  if (deviceId != null) {
                    ref.read(deviceProvider.notifier).setDp(deviceId, AppConstants.dpMode, mode);
                  }
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
