import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'home_page.dart';

void main() {
  runApp(const TrainApp());
}

class TrainApp extends StatefulWidget {
  const TrainApp({super.key});

  @override
  State<TrainApp> createState() => _TrainAppState();
}

class _TrainAppState extends State<TrainApp> {
  // false = tema chiaro, true = tema scuro
  bool _temaScuro = false;

  // Cambia la modalità del tema
  void _cambiaTema() {
    setState(() {
      _temaScuro = !_temaScuro;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Train App DEMO',

      // Temi disponibili
      theme: AppTheme.tema,
      darkTheme: AppTheme.temaScuro,

      // Sceglie il tema attivo
      themeMode: _temaScuro ? ThemeMode.dark : ThemeMode.light,

      // Passa lo stato e la funzione alla HomePage
      home: HomePage(temaScuro: _temaScuro, cambiaTema: _cambiaTema),
    );
  }
}
