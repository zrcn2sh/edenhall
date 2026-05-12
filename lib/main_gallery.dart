import 'package:flutter/material.dart';

/// 갤러리 웹: `flutter run -d chrome -t lib/main_gallery.dart`
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Edenhall — 갤러리 웹 (main_gallery.dart)'),
        ),
      ),
    ),
  );
}
