import 'package:flutter/material.dart';
import 'main_shell.dart';

/// App shell entry point — bottom nav between track picker and profile.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MainShell();
  }
}
