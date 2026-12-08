import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:aptiquest/controllers/game_controller.dart';
import 'package:aptiquest/screens/game_mode/mode_select_screen.dart';
import 'package:aptiquest/views/learn_screen.dart';
import 'package:aptiquest/views/onboarding_screen.dart';

void main() {
  testWidgets('OnboardingScreen renders pages and navigates slides', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Master Aptitude Skills'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Practice & Compete'), findsOneWidget);
  });

  testWidgets('ModeSelectScreen displays all 4 game modes', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => GameController(),
        child: const MaterialApp(
          home: ModeSelectScreen(topic: 'Quantitative Aptitude'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Practice Mode'), findsOneWidget);
    expect(find.text('Timed Mode'), findsOneWidget);
    expect(find.text('Challenge Mode'), findsOneWidget);
    expect(find.text('Survival Mode'), findsOneWidget);
  });

  testWidgets('LearnScreen expands formula sheets on tap', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LearnScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Quantitative Aptitude'), findsOneWidget);
    await tester.tap(find.text('Quantitative Aptitude'));
    await tester.pumpAndSettle();

    expect(find.text('Percentage'), findsOneWidget);
  });
}
