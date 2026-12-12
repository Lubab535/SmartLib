import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lib_smart/shared/widgets/animated_content.dart';

void main() {
  testWidgets('replaces content immediately when reduced motion is enabled', (
    tester,
  ) async {
    var showData = false;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Scaffold(
                body: Column(
                  children: [
                    TextButton(
                      onPressed: () => setState(() => showData = true),
                      child: const Text('Load data'),
                    ),
                    AnimatedContent(
                      stateKey: showData ? 'data' : 'loading',
                      child: Text(showData ? 'Loaded' : 'Loading'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Load data'));
    await tester.pump();

    expect(find.text('Loaded'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
