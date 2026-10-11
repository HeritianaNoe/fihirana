import 'dart:io' show Platform; // 1. Ampio ity mba hahafahana mampiasa ny Platform
import 'package:flutter/foundation.dart' show kIsWeb; // Raha misy Web koa
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/window_manager.dart'; 
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. ATAO NY TEST HO AN'NY DESKTOP ETO:
  // Jereo raha tsy Web ary raha Windows, macOS, na Linux ilay fitaovana mampiasa azy
  if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
    await windowManager.ensureInitialized();

    WindowOptions windowOptions = const WindowOptions(
      size: Size(500, 660),          
      minimumSize: Size(500, 660),     
      center: true,                 
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
      title: "Fihirana",
    );
    
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
      await windowManager.setResizable(false); // Tsy azo ahalalana na ahenana
    });
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const FihiranaApp());
}

class FihiranaApp extends StatelessWidget {
  const FihiranaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fihirana Katolika',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}