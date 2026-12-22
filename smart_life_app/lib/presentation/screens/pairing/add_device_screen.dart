import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_life_app/core/constants/route_names.dart';
import 'package:smart_life_app/presentation/providers/pairing_provider.dart';

class AddDeviceScreen extends StatefulWidget {
  const AddDeviceScreen({super.key});

  @override
  State<AddDeviceScreen> createState() => _AddDeviceScreenState();
}

class _AddDeviceScreenState extends State<AddDeviceScreen> {
  final ssidCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final tokenCtrl = TextEditingController();
  int _selectedIndex = 0;

  @override
  void dispose() {
    ssidCtrl.dispose();
    passwordCtrl.dispose();
    tokenCtrl.dispose();
    super.dispose();
  }

  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final pairing = ref.watch(pairingProvider);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Add Device'),
            leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.go(AppRoutes.dashboard)),
          ),
          body: Column(
            children: [
              ToggleButtons(
                isSelected: [_selectedIndex == 0, _selectedIndex == 1],
                children: const [
                  Icon(Icons.wifi),
                  Icon(Icons.bluetooth),
                ],
                onPressed: (i) => setState(() => _selectedIndex = i),
              ),
              Expanded(
                child: _selectedIndex == 0 ? _wifiForm(ref, pairing) : _bleForm(ref, pairing),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _wifiForm(WidgetRef ref, PairingState pairing) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: ssidCtrl,
            decoration: const InputDecoration(labelText: 'Wi-Fi SSID'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: passwordCtrl,
            decoration: const InputDecoration(labelText: 'Wi-Fi Password'),
            obscureText: true,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: tokenCtrl,
            decoration: const InputDecoration(labelText: 'Tuya Token (optional)'),
          ),
          const SizedBox(height: 24),
          if (pairing.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(pairing.error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: pairing.isPairing
                  ? null
                  : () => ref.read(pairingProvider.notifier).pairWiFi(
                        ssid: ssidCtrl.text,
                        password: passwordCtrl.text,
                        token: tokenCtrl.text,
                      ),
              child: pairing.isPairing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Pair Wi-Fi Device'),
            ),
          ),
          const SizedBox(height: 16),
          if (pairing.progress > 0)
            LinearProgressIndicator(value: pairing.progress),
        ],
      ),
    );
  }

  Widget _bleForm(WidgetRef ref, PairingState pairing) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Make sure your BLE device is in pairing mode.'),
          const SizedBox(height: 24),
          TextField(
            controller: tokenCtrl,
            decoration: const InputDecoration(labelText: 'BLE Token (optional)'),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: pairing.isPairing
                  ? null
                  : () => ref.read(pairingProvider.notifier).pairBle(tokenCtrl.text),
              child: pairing.isPairing
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Pair BLE Device'),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: pairing.isScanning ? null : () => ref.read(pairingProvider.notifier).startScan(),
              child: pairing.isScanning
                  ? const Text('Scanning...')
                  : const Text('Scan for BLE Devices'),
            ),
          ),
          const SizedBox(height: 16),
          if (pairing.discoveredDevices.isNotEmpty) ...[
            const Text('Discovered:', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ...pairing.discoveredDevices.map((d) => ListTile(
                  title: Text(d),
                  trailing: const Icon(Icons.chevron_right),
                )),
          ],
        ],
      ),
    );
  }
}
