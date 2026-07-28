// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'services/app_provider.dart';
import 'screens/main_shell.dart';
import 'utils/app_theme.dart';

void main() {
  // Wajib dipanggil sebelum runApp agar splash tetap tampil saat inisialisasi
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Status bar transparan
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Hanya portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const FiltirtaApp());
}

class FiltirtaApp extends StatefulWidget {
  const FiltirtaApp({super.key});

  @override
  State<FiltirtaApp> createState() => _FiltirtaAppState();
}

class _FiltirtaAppState extends State<FiltirtaApp> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Simulasi inisialisasi (load preferences, dll)
    // Splash akan hilang setelah ini selesai
    await Future.delayed(const Duration(milliseconds: 2000));
    FlutterNativeSplash.remove();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'FILTIRTA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const MainShell(),
      ),
    );
  }
}
