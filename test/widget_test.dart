import 'package:dongne_front/features/auth/data/auth_repository.dart';
import 'package:dongne_front/features/auth/presentation/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('로그인 화면에 Google 버튼이 보인다', (tester) async {
    await tester.pumpWidget(MaterialApp(home: LoginScreen(auth: MockAuthRepository())));
    expect(find.text('동네가득'), findsOneWidget);
    expect(find.text('Google로 계속하기'), findsOneWidget);
  });
}
