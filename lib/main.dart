import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Import screens
import 'screens/home_page.dart';
import 'screens/cp_list_page.dart';
import 'screens/quiz_page.dart'; 
// Evaluation page import removed

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ARsitektur',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E293B),
          primary: const Color(0xFF1E293B),
          secondary: const Color(0xFFE76F51),
          tertiary: const Color(0xFF2A9D8F),
          surface: Colors.white,
          background: const Color(0xFFF8F9FA),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/cp_list': (context) => const CPListPage(),
        '/quiz': (context) => const QuizPage(),
      },
    );
  }
}