import 'package:flutter/material.dart';
import 'features/shell/shell_page.dart';

class SaudeEmDiaApp extends StatelessWidget {
  const SaudeEmDiaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Saúde em Dia',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087F8C), brightness: Brightness.light),
      scaffoldBackgroundColor: const Color(0xFFF4F7F8),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF4F7F8), centerTitle: false),
      cardTheme: const CardThemeData(color: Colors.white, elevation: 0, margin: EdgeInsets.zero),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
    ),
    home: const ShellPage(),
  );
}
