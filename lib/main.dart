import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:taugeku_mobile03/core/app_colors.dart';
import 'package:taugeku_mobile03/core/app_constants.dart';
import 'package:taugeku_mobile03/core/app_theme.dart';
import 'package:taugeku_mobile03/firebase_options.dart';
import 'package:taugeku_mobile03/providers/activity_provider.dart';
import 'package:taugeku_mobile03/providers/auth_provider.dart';
import 'package:taugeku_mobile03/providers/batch_provider.dart';
import 'package:taugeku_mobile03/providers/device_provider.dart';
import 'package:taugeku_mobile03/providers/navigation_provider.dart';
import 'package:taugeku_mobile03/providers/sensor_provider.dart';
import 'package:taugeku_mobile03/providers/toast_provider.dart';
import 'package:taugeku_mobile03/providers/watering_provider.dart';
import 'package:taugeku_mobile03/screens/login_screen.dart';
import 'package:taugeku_mobile03/screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    DevicePreview(
      builder: (context) => const TaugeKuApp()
    ),
  );
}

class TaugeKuApp extends StatelessWidget {
  const TaugeKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => ToastProvider()),

        ChangeNotifierProxyProvider<AuthProvider, DeviceProvider>(
          create: (_) => DeviceProvider(), 
          update: (_, auth, provider) => provider!..setUser(auth.userId),
        ),
        ChangeNotifierProxyProvider<AuthProvider, BatchProvider>(
          create: (_) => BatchProvider(), 
          update: (_, auth, provider) => provider!..setUser(auth.userId),
        ),
        ChangeNotifierProxyProvider<AuthProvider, ActivityProvider>(
          create: (_) => ActivityProvider(), 
          update: (_, auth, provider) => provider!..setUser(auth.userId),
        ),
        ChangeNotifierProxyProvider2<AuthProvider, DeviceProvider, WateringProvider>(
          create: (_) => WateringProvider(), 
          update: (_, auth, devices, provider) => provider!
            ..setTarget(
              userId: auth.userId, 
              deviceId: devices.selectedDevice?.id, 
              deviceOnline: devices.selectedDevice?.isOnline ?? false, 
              isConnected: devices.isConnected ?? false, 
              durationSeconds:
                  devices.selectedDevice?.wateringSeconds ?? AppConstants.wateringSeconds,
            )
        ),
        ChangeNotifierProxyProvider2<AuthProvider, DeviceProvider, SensorProvider>(
          create: (_) => SensorProvider(), 
          update: (_, auth, devices, provider) => provider!
            ..setTarget(userId: auth.userId, deviceId: devices.selectedDevice?.id),
        ),
      ],
      child: MaterialApp(
        title: 'TaugeKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isInitializing) {
      return const Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: CircularProgressIndicator(
            color: AppColors.pink500,
          ),
        ),
      );
    }

    return auth.isLoggedIn ? const MainShell() : const LoginScreen();
  }
}