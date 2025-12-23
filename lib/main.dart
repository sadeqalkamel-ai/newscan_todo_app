import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // أضف هذا الاستيراد
import 'package:provider/provider.dart';
import 'providers/todo_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart'; // أضفنا
import 'screens/about_screen.dart'; // أضفنا
import 'services/notification_service.dart'; // أضفنا

void main() async {
  // مهم: هذا السطر ضروري قبل runApp
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة خدمة الإشعارات
  await NotificationService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TodoProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'مدير المهام المتقدم',
            theme: themeProvider.currentTheme, // ⬅️ غيّر هذا السطر
            initialRoute: '/',
            routes: {
              '/': (context) => const HomeScreen(),
              '/stats': (context) => const StatsScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/about': (context) => const AboutScreen(),
            },
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ar'), Locale('en')],
          );
        },
      ),
    );
  }

  // ⚠️ احذف أو علّق دالتي _buildLightTheme و _buildDarkTheme
  // لأن theme_provider.dart يحوي الثيمات
}
  // ThemeData _buildLightTheme() {
  //   return ThemeData(
  //     brightness: Brightness.light,
  //     primarySwatch: Colors.blue,
  //     fontFamily: 'Tajawal',
  //     appBarTheme: const AppBarTheme(
  //       color: Colors.blue,
  //       centerTitle: true,
  //       elevation: 2,
  //       titleTextStyle: TextStyle(
  //         color: Colors.white,
  //         fontSize: 20,
  //         fontWeight: FontWeight.bold,
  //       ),
  //     ),
  //     textTheme: const TextTheme(
  //       bodyLarge: TextStyle(color: Colors.black87),
  //       bodyMedium: TextStyle(color: Colors.black87),
  //       titleLarge: TextStyle(color: Colors.black87),
  //       titleMedium: TextStyle(color: Colors.black87),
  //       titleSmall: TextStyle(color: Colors.black87),
  //     ),
  //     cardColor: Colors.white,
  //     dialogBackgroundColor: Colors.white,
  //   );
  // }

  // ThemeData _buildDarkTheme() {
  //   return ThemeData(
  //     brightness: Brightness.dark,
  //     primaryColor: Colors.blueGrey,
  //     primarySwatch: Colors.blueGrey,
  //     fontFamily: 'Tajawal',
  //     appBarTheme: const AppBarTheme(
  //       color: Colors.blueGrey,
  //       centerTitle: true,
  //       elevation: 2,
  //       titleTextStyle: TextStyle(
  //         color: Colors.white,
  //         fontSize: 20,
  //         fontWeight: FontWeight.bold,
  //       ),
  //     ),
  //     textTheme: const TextTheme(
  //       bodyLarge: TextStyle(color: Colors.white),
  //       bodyMedium: TextStyle(color: Colors.white),
  //       titleLarge: TextStyle(color: Colors.white),
  //       titleMedium: TextStyle(color: Colors.white),
  //       titleSmall: TextStyle(color: Colors.white),
  //     ),
  //     cardColor: Colors.grey[800],
  //     dialogBackgroundColor: Colors.grey[800],
  //     scaffoldBackgroundColor: Colors.grey[900],
  //     dividerColor: Colors.white54,
  //     inputDecorationTheme: InputDecorationTheme(
  //       labelStyle: const TextStyle(color: Colors.white70),
  //       hintStyle: const TextStyle(color: Colors.white54),
  //       border: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(8),
  //         borderSide: const BorderSide(color: Colors.white54),
  //       ),
  //       enabledBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(8),
  //         borderSide: const BorderSide(color: Colors.white54),
  //       ),
  //       focusedBorder: OutlineInputBorder(
  //         borderRadius: BorderRadius.circular(8),
  //         borderSide: const BorderSide(color: Colors.blue),
  //       ),
  //     ),
  //   );
  // }

