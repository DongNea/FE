import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/map/presentation/home_shell.dart';

class DongneApp extends StatelessWidget {
  const DongneApp({super.key, required this.auth});

  final AuthRepository auth;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '동네가득',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: FutureBuilder<bool>(
        future: auth.hasSession(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Scaffold();
          return snapshot.data! ? HomeShell(auth: auth) : LoginScreen(auth: auth);
        },
      ),
    );
  }
}
