import 'package:material_ui/material_ui.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';

class OfflineBanner extends StatelessWidget {
  final bool isOnline;

  const OfflineBanner({super.key, this.isOnline = false});

  @override
  Widget build(BuildContext context) {
    if (isOnline) return const SizedBox.shrink();
    return Container(
      color: Colors.orange.withValues( alpha: 0.15),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: Colors.orange, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'You appear to be offline. Some device controls may be unavailable.',
              style: TextStyle(fontSize: 12, color: Colors.orange),
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Retry', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }
}
