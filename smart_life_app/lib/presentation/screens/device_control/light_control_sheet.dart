import 'dart:async';
import 'dart:math' show atan2, pi, sqrt;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_life_app/core/constants/app_constants.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';
import 'package:smart_life_app/presentation/providers/device_provider.dart';

class LightControlSheet extends ConsumerStatefulWidget {
  const LightControlSheet({super.key});

  @override
  ConsumerState<LightControlSheet> createState() => _LightControlSheetState();
}

class _LightControlSheetState extends ConsumerState<LightControlSheet> {
  double _brightness = 50;
  double _hue = 0;
  double _saturation = 100;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _sendDp(String code, dynamic value) {
    final device = ModalRoute.of(context)?.settings.arguments as String?;
    if (device == null) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(deviceProvider.notifier).setDp(device, code, value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final deviceId = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Light Control'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Power'),
            value: _brightness > 0,
            onChanged: (v) => _sendDp(AppConstants.dpSwitch, v),
          ),
          const SizedBox(height: 24),
          const Text('Brightness', style: TextStyle(fontWeight: FontWeight.w600)),
          Slider(
            value: _brightness,
            min: 0,
            max: 100,
            divisions: 100,
            activeColor: AppTheme.primary,
            onChanged: (v) {
              setState(() => _brightness = v);
              _sendDp(AppConstants.dpBrightness, v.toInt());
            },
          ),
          const SizedBox(height: 32),
          const Text('Color', style: TextStyle(fontWeight: FontWeight.w600)),
          ColorWheel(
            hue: _hue,
            saturation: _saturation,
            onChanged: (h, s) {
              setState(() {
                _hue = h;
                _saturation = s;
              });
              _sendDp(AppConstants.dpColor, {'h': h.toInt(), 's': s.toInt(), 'v': 100});
            },
          ),
          if (deviceId != null) Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text('Device: $deviceId', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}

class ColorWheel extends StatelessWidget {
  final double hue;
  final double saturation;
  final void Function(double, double) onChanged;

  const ColorWheel({
    super.key,
    required this.hue,
    required this.saturation,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) {
        final box = context.findRenderObject() as RenderBox;
        final offset = details.localPosition;
        final center = Offset(box.size.width / 2, box.size.height / 2);
        final dx = offset.dx - center.dx;
        final dy = offset.dy - center.dy;
        final h = (atan2(dy, dx) * 180 / pi + 360) % 360;
        final s = ((sqrt(dx * dx + dy * dy) / (box.size.width / 2)) * 100).clamp(0, 100);
        onChanged(h, s as double);
      },
      child: Container(
        height: 200,
        width: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: SweepGradient(
            colors: List.generate(12, (i) => HSVColor.fromAHSV(1, i * 30.0, 1.0, 1.0).toColor()),
          ),
        ),
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: HSVColor.fromAHSV(1, hue, saturation / 100, 1.0).toColor(),
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
        ),
      ),
    );
  }
}
