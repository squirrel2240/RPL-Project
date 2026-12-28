import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/sensor_provider.dart';
import 'shared/theme.dart';
import 'widgets/status_card.dart';
import 'widgets/control_card.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => SensorProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SensorNodes Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
  }
}

// Modul 7: tampilkan Login jika belum ada token, Dashboard jika sudah
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    context.read<SensorProvider>().checkSession().whenComplete(() {
      if (mounted) setState(() => _checked = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isAuthenticated = context.select<SensorProvider, bool>(
      (p) => p.isAuthenticated,
    );
    return isAuthenticated ? const DashboardScreen() : const LoginScreen();
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Modul 6: otomatis memuat data dari server saat aplikasi dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SensorProvider>().fetchAndSyncData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final sensorProvider = context.watch<SensorProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SENSOR MONITORING'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout, color: AppColors.textDark),
            onPressed: () => context.read<SensorProvider>().logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (sensorProvider.isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: LinearProgressIndicator(color: AppColors.primary),
            ),
          if (sensorProvider.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                sensorProvider.errorMessage!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
            ),
          ...sensorProvider.sensors.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: StatusCard(
                label: s.name,
                value: s.value,
                unit: s.unit,
                status: s.state,
              ),
            ),
          ),
          // Kartu kendali lampu: Switch mengirim POST /light-control/toggle
          ControlCard(
            isLightOn: sensorProvider.isLightOn,
            brightness: sensorProvider.brightness,
            onChanged: (_) =>
                context.read<SensorProvider>().toggleLightRemote(),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: sensorProvider.isLoading
                ? null
                : () => context.read<SensorProvider>().fetchAndSyncData(),
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh dari API'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              context.read<SensorProvider>().updateTemperature('S1', 45.0);
            },
            child: const Text('Simulasi Overheat (S1)'),
          ),
        ],
      ),
    );
  }
}
