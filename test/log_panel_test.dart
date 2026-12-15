import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xiso_studio/widgets.dart';

Widget _wrap(LogPanel panel) => MaterialApp(
      home: Scaffold(
        body: SizedBox(width: 400, height: 250, child: panel),
      ),
    );

void main() {
  testWidgets('LogPanel monta já na última linha', (tester) async {
    final lines = List.generate(200, (i) => 'linha $i');
    await tester.pumpWidget(_wrap(LogPanel(
      lines: lines,
      busy: false,
      cutLabel: (n) => 'omitidas $n',
    )));
    await tester.pump();
    await tester.pump();

    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(
      scroll.position.pixels,
      closeTo(scroll.position.maxScrollExtent, 1.0),
    );
    expect(find.text('linha 199'), findsOneWidget);
  });

  testWidgets('LogPanel corta o excesso acima de 1000 linhas', (tester) async {
    final lines = List.generate(1001, (i) => 'linha $i');
    await tester.pumpWidget(_wrap(LogPanel(
      lines: lines,
      busy: false,
      cutLabel: (n) => 'omitidas $n',
    )));
    await tester.pump();
    await tester.pump();

    expect(find.text('linha 0'), findsNothing);
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable));
    scroll.position.jumpTo(0);
    await tester.pump();
    expect(find.text('omitidas 1'), findsOneWidget);
  });
}
