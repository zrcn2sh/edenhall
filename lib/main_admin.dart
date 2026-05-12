import 'package:flutter/material.dart';

/// 어드민 웹: `flutter run -d chrome -t lib/main_admin.dart`
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Edenhall — 어드민 웹 (main_admin.dart)'),
        ),
      ),
    ),
  );
}
