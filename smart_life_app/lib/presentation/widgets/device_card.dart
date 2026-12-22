import 'package:material_ui/material_ui.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';
import 'package:smart_life_app/domain/models/smart_device.dart';

class DeviceCard extends StatelessWidget {
  final SmartDevice device;
  final bool isOn;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const DeviceCard({
    super.key,
    required this.device,
    required this.isOn,
    required this.onToggle,
    required this.onTap,
  });

  IconData _iconForType() {
    switch (device.type) {
      case DeviceType.light:
        return Icons.lightbulb;
      case DeviceType.thermostat:
        return Icons.thermostat;
      case DeviceType.switch_:
        return Icons.power;
      case DeviceType.sensor:
        return Icons.sensors;
      case DeviceType.curtain:
        return Icons.blinds;
      case DeviceType.unknown:
        return Icons.devices;
    }
  }

  Color _statusColor() {
    if (!device.isOnline) return AppTheme.offline;
    return isOn ? AppTheme.online : AppTheme.offline;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: (isOn ? AppTheme.primary : AppTheme.offline).withValues( alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(_iconForType(),
                    color: isOn ? AppTheme.primary : AppTheme.offline, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                device.name.isEmpty ? 'Unknown Device' : device.name,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: _statusColor(), shape: BoxShape.circle),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: Switch(
                  value: isOn,
                  onChanged: (_) => onToggle(),
                  activeThumbColor: AppTheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
