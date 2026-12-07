import 'dart:io';

import 'package:flutter/material.dart';

import '../models.dart';
import 'history_screen.dart';
import 'results_screen.dart';
import 'screening_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _isDark = false;
  bool _isAnalyzing = false;
  AnalyzeResult? _latestResult;
  File? _latestImage;
  final List<HistoryEntry> _history = [];

  void _setAnalyzing(bool value) => setState(() => _isAnalyzing = value);

  void _setResult(AnalyzeResult result, File? image, String fileName) {
    setState(() {
      _latestResult = result;
      _latestImage = image;
      _history.insert(
        0,
        HistoryEntry(fileName: fileName, date: DateTime.now(), result: result, imagePath: image?.path),
      );
      _index = 1;
    });
  }

  void _clearHistory() => setState(() => _history.clear());
  void _toggleDark() => setState(() => _isDark = !_isDark);

  @override
  Widget build(BuildContext context) {
    final pages = [
      ScreeningScreen(
        isAnalyzing: _isAnalyzing,
        onAnalyzingChanged: _setAnalyzing,
        onResult: _setResult,
      ),
      ResultsScreen(result: _latestResult, image: _latestImage, isAnalyzing: _isAnalyzing),
      HistoryScreen(history: _history),
      SettingsScreen(isDark: _isDark, onToggleDark: _toggleDark, onClearHistory: _clearHistory),
    ];

    final theme = Theme.of(context);
    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF146A72), brightness: Brightness.dark),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDark ? darkTheme : theme,
      home: Scaffold(
        body: SafeArea(child: pages[_index]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search), label: 'Chunguza'),
            NavigationDestination(icon: Icon(Icons.description_outlined), selectedIcon: Icon(Icons.description), label: 'Matokeo'),
            NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'Historia'),
            NavigationDestination(icon: Icon(Icons.menu_outlined), selectedIcon: Icon(Icons.menu), label: 'Zaidi'),
          ],
        ),
      ),
    );
  }
}
