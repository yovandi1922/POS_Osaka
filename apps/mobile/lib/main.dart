// apps/mobile/lib/main.dart
// Entry point aplikasi kasir. Jalankan: flutter run --dart-define-from-file=env.json
import 'package:coffee_core/coffee_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'config.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'state/auth_controller.dart';
import 'state/cart.dart';
import 'state/tab_nav.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Nunito'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });

  if (AppConfig.missing.isNotEmpty) {
    runApp(_ConfigErrorApp(missing: AppConfig.missing));
    return;
  }

  await sb.Supabase.initialize(url: AppConfig.supabaseUrl, publishableKey: AppConfig.supabaseAnonKey);
  final client = sb.Supabase.instance.client;
  final repo = CoffeeRepository(client);

  runApp(
    MultiProvider(
      providers: [
        Provider<CoffeeRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => AuthController(client, repo)),
        ChangeNotifierProvider(create: (_) => Cart()),
        ChangeNotifierProvider(create: (_) => TabNav()),
        Provider<CoffeeApi>(
          create: (_) => CoffeeApi(
            baseUrl: AppConfig.apiBaseUrl,
            accessToken: () => client.auth.currentSession?.accessToken,
          ),
        ),
      ],
      child: const CoffeePosApp(),
    ),
  );
}

class CoffeePosApp extends StatelessWidget {
  const CoffeePosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee POS',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _AuthGate(),
    );
  }
}

/// Cek sesi → LoginScreen atau MainShell (tab Home, Kasir, Stok, Pengeluaran, Laporan, Asisten).
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (auth.initializing) return const _Splash();
    return auth.isSignedIn ? const MainShell() : const LoginScreen();
  }
}

/// Layar pembuka singkat saat sesi diperiksa.
class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppGradients.header),
        child: Stack(children: [
          Positioned.fill(child: Bubbles()),
          Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Image(image: AssetImage('assets/images/logo_osaka_white.png'), height: 150),
              SizedBox(height: 16),
              Text('Coffee POS', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
              SizedBox(height: 18),
              SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.skyLight)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp({required this.missing});

  final List<String> missing;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Konfigurasi belum lengkap: ${missing.join(', ')}.\n\n'
              'Salin env.example.json menjadi env.json, isi nilainya, lalu jalankan:\n'
              'flutter run --dart-define-from-file=env.json',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
