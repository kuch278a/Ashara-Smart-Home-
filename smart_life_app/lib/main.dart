import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_life_app/core/theme/app_theme.dart';
import 'package:smart_life_app/core/constants/route_names.dart';
import 'package:smart_life_app/presentation/screens/auth/login_screen.dart';
import 'package:smart_life_app/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:smart_life_app/presentation/screens/device_control/light_control_sheet.dart';
import 'package:smart_life_app/presentation/screens/device_control/thermostat_control_sheet.dart';
import 'package:smart_life_app/presentation/screens/pairing/add_device_screen.dart';
import 'package:smart_life_app/presentation/screens/scenes/scenes_screen.dart';

void main() {
  runApp(const ProviderScope(child: SmartLifeApp()));
}

class SmartLifeApp extends StatelessWidget {
  const SmartLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Smart Life',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: AppRoutes.dashboard,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.dashboard,
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.scenes,
      builder: (context, state) => const ScenesScreen(),
    ),
    GoRoute(
      path: AppRoutes.addDevice,
      builder: (context, state) => const AddDeviceScreen(),
    ),
    GoRoute(
      path: AppRoutes.lightControl,
      builder: (context, state) => const LightControlSheet(),
    ),
    GoRoute(
      path: AppRoutes.thermostatControl,
      builder: (context, state) => const ThermostatControlSheet(),
    ),
  ],
);
