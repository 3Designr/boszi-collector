import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/app_db.dart';
import 'ui/home_page.dart';
import 'ui/people_page.dart';
import 'ui/statistics_page.dart';
import 'ui/splash_page.dart';
// ✅ 1. IMPORT THE NEW MENU PAGE
import 'ui/menu_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock landscape only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Ensure DB initialized early
  await AppDb.instance.init();

  runApp(const OrderEntryApp());
}

class OrderEntryApp extends StatelessWidget {
  const OrderEntryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rendelés rögzítő',
      debugShowCheckedModeBanner: false,

      // 🌞 Light theme (kept minimal)
      theme: ThemeData(useMaterial3: true, brightness: Brightness.light),

      // 🌙 Dark theme (primary)
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),

      // 🔒 Force dark mode everywhere
      themeMode: ThemeMode.dark,

      initialRoute: Routes.splash,
      routes: {
        Routes.splash: (context) => SplashPage(
          onFinished: () {
            Navigator.of(context).pushReplacementNamed(Routes.home);
          },
        ),
        Routes.home: (_) => const HomePage(),
        Routes.people: (_) => const PeoplePage(),
        Routes.statistics: (_) => const StatisticsPage(),
        // ✅ 2. ADD THE MISSING ROUTE HERE
        Routes.menu: (_) => const MenuPage(),
      },
    );
  }
}

class Routes {
  static const splash = '/splash';
  static const home = '/';
  static const people = '/people';
  static const statistics = '/statistics';
  static const menu = '/menu';
}
