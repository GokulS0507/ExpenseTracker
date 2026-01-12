import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'providers/expense_provider.dart';
import 'providers/settings_provider.dart';
import 'theme/app_theme.dart';
import 'screens/main_screen.dart';
import 'screens/splash_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_page.dart';
import 'services/notification_service.dart';
import 'services/encryption_service.dart';
import 'widgets/pin_lock_overlay.dart';

bool isFirebaseInitialized = false;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    // Try with generated options first
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    isFirebaseInitialized = true;
  } catch (e) {
    if (e is UnsupportedError || e.toString().contains('DefaultFirebaseOptions')) {
      try {
        // Fallback to native initialization (works if google-services.json is present)
        await Firebase.initializeApp();
        isFirebaseInitialized = true;
      } catch (e2) {
        debugPrint("Native Firebase initialization failed: $e2");
        isFirebaseInitialized = false;
      }
    } else {
      debugPrint("Firebase initialization failed: $e");
      isFirebaseInitialized = false;
    }
  }
  MobileAds.instance.initialize();
  
  // Initialize notification service
  await NotificationService().initialize();
  
  // Initialize security
  await EncryptionService().initialize();
  
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const MainApp(),
    ),
  );
}


final GlobalKey<PinLockOverlayState> pinLockKey = GlobalKey<PinLockOverlayState>();

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> with WidgetsBindingObserver {
  DateTime? _pausedTime;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _enableSecureMode();
  }

  Future<void> _enableSecureMode() async {
    try {
      // await ScreenProtector.protectDataLeakageOn();
      // await ScreenProtector.preventScreenshotOn();
    } catch (e) {
      debugPrint('Error enabling secure mode: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedTime = DateTime.now();
      // Lock immediately when going to background to ensure security on resume
      pinLockKey.currentState?.lock(); 
    } else if (state == AppLifecycleState.resumed) {
      if (_pausedTime != null) {
        final diff = DateTime.now().difference(_pausedTime!);
        // Logic handled by the lock overlay now, but we can enforce strictness
         _pausedTime = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
      child: MaterialApp(
        title: 'SmartSpend',
        theme: settings.currentTheme,
        darkTheme: settings.currentDarkTheme,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        home: const SplashScreen(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isFirebaseInitialized) {
       // Even if FB not initialized, we use local auth now
    }
    return StreamBuilder<User?>(
      stream: AuthService().user,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          return PinLockOverlay(
             key: pinLockKey,
             uid: snapshot.data!.uid,
             child: const MainScreen(),
          );
        }
        return const LoginPage();
      },
    );
  }
}
