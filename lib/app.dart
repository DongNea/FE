import 'package:flutter/material.dart';

import 'core/l10n/l10n.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/language_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/map/presentation/home_shell.dart';

class DongneApp extends StatefulWidget {
  const DongneApp({super.key, required this.auth});

  final AuthRepository auth;

  @override
  State<DongneApp> createState() => _DongneAppState();
}

class _DongneAppState extends State<DongneApp> {
  AuthRepository get auth => widget.auth;

  @override
  void initState() {
    super.initState();
    L10n.locale.addListener(_refresh);
  }

  @override
  void dispose() {
    L10n.locale.removeListener(_refresh);
    super.dispose();
  }

  /// 언어가 바뀌면 열려 있는 화면까지 모두 다시 그린다. (화면 이동 기록은 그대로)
  void _refresh() {
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    setState(() {});
    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    // 처음 언어를 고르면 첫 화면으로 넘어간다.
    key: ValueKey(L10n.chosen),
    title: tr('동네가득', 'Dongne Gadeuk'),
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: !L10n.chosen
        ? const LanguageScreen()
        : FutureBuilder<bool>(
            future: auth.hasSession(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Scaffold();
              return snapshot.data! ? HomeShell(auth: auth) : LoginScreen(auth: auth);
            },
          ),
  );
}
