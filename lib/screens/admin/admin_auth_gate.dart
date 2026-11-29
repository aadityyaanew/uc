import 'package:flutter/material.dart';
import 'admin_login_screen.dart';
import 'admin_screen.dart';

class AdminAuthGate extends StatefulWidget {
  final VoidCallback onExitToApp;

  const AdminAuthGate({
    super.key,
    required this.onExitToApp,
  });

  @override
  State<AdminAuthGate> createState() => _AdminAuthGateState();
}

class _AdminAuthGateState extends State<AdminAuthGate> {
  // In-session unlocked state for the admin console
  static bool _sessionUnlocked = false;

  @override
  Widget build(BuildContext context) {
    if (_sessionUnlocked) {
      return AdminScreen(
        onBackToApp: () {
          widget.onExitToApp();
        },
      );
    }

    return AdminLoginScreen(
      onLoginSuccess: () {
        setState(() {
          _sessionUnlocked = true;
        });
      },
      onBackToApp: widget.onExitToApp,
    );
  }
}
