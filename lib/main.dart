import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'controllers/game_controller.dart';
import 'utils/themes.dart';
import 'views/splash_screen.dart';
import 'views/onboarding_screen.dart';
import 'views/auth_screen.dart';
import 'views/dashboard_screen.dart';
import 'views/faculty_dashboard_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // NOTE: Run `flutterfire configure` to regenerate platform-specific options
  // matching your chosen Firebase project (currently main.dart uses aptiquests-51b10
  // while android/app/google-services.json references aptiquest-999df).
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyA8rGnebNxAp9D8X4SFluNmL4E0vuNaudA",
      appId: "1:852689268332:web:9876e937346474fbbd3249",
      messagingSenderId: "852689268332",
      projectId: "aptiquests-51b10",
      storageBucket: "aptiquests-51b10.firebasestorage.app",
      authDomain: "aptiquests-51b10.firebaseapp.com",
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => GameController()),
      ],
      child: MaterialApp(
        title: 'AptiQuest',
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/onboarding': (context) => const OnboardingScreen(),
          '/auth': (context) => const AuthScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/faculty_dashboard': (context) => const FacultyDashboardScreen(),
        },
      ),
    );
  }
}
