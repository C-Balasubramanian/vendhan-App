import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const VendhanBillingApp());
}

class VendhanBillingApp extends StatefulWidget {
  const VendhanBillingApp({super.key});

  @override
  State<VendhanBillingApp> createState() => _VendhanBillingAppState();
}

class _VendhanBillingAppState extends State<VendhanBillingApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VendhanGarms',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.classicTheme,
      home: SplashScreen(appState: _appState),
    );
  }
}
