import 'package:coloring_game/screens/settings_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openSettings(WidgetTester tester, LinkOpener openLink) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showSettingsDialog(context, openLink: openLink),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Reads "What is 7 × 8?" from the gate and returns the product.
int gateAnswer(WidgetTester tester) {
  final question = tester.widget<Text>(find.textContaining('What is ')).data!;
  final factors = RegExp(r'\d+').allMatches(question).map((m) => m[0]!);
  return factors.map(int.parse).reduce((a, b) => a * b);
}

Future<void> answerGate(WidgetTester tester, int answer) async {
  await tester.enterText(find.byType(TextField), '$answer');
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

void main() {
  final row = find.byKey(const Key('privacy-policy'));

  testWidgets('privacy policy opens after the grown-up check', (tester) async {
    final opened = <Uri>[];
    await openSettings(tester, (url) async {
      opened.add(url);
      return true;
    });

    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('Ask a grown-up'), findsOneWidget);
    expect(opened, isEmpty);

    await answerGate(tester, gateAnswer(tester));
    expect(opened, [Uri.parse(privacyPolicyUrl)]);
  });

  testWidgets('a wrong answer or Cancel never leaves the app', (tester) async {
    final opened = <Uri>[];
    await openSettings(tester, (url) async {
      opened.add(url);
      return true;
    });

    await tester.tap(row);
    await tester.pumpAndSettle();
    await answerGate(tester, 1);
    expect(find.text('Ask a grown-up'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(opened, isEmpty);
  });

  testWidgets('shows the address when no browser can open it', (tester) async {
    await openSettings(tester, (_) async => false);

    await tester.tap(row);
    await tester.pumpAndSettle();
    await answerGate(tester, gateAnswer(tester));

    expect(find.textContaining("Couldn't open the page"), findsOneWidget);
    expect(find.textContaining(privacyPolicyUrl), findsOneWidget);
  });

  testWidgets('fits small phones in both orientations', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final size in const [Size(320, 568), Size(568, 320)]) {
      tester.view.physicalSize = size;
      await openSettings(tester, (_) async => true);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(row.hitTestable(), findsOneWidget, reason: '$size');
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    }
  });
}
