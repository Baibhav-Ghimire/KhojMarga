import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MargaApp());
}

class MargaApp extends StatelessWidget {
  const MargaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MargaKhoj',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AuthGate(),
    );
  }
}
