import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/brand/care360_professional_quick_actions.dart';

void main() {
  testWidgets('Every destination remains reachable at large text size', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final opened = <Care360ProfessionalDestination>[];
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2)),
        child: Scaffold(body: SingleChildScrollView(
          child: Care360ProfessionalQuickActions(onOpen: opened.add),
        )),
      ),
    ));
    await tester.pumpAndSettle();
    for (final destination in Care360ProfessionalDestination.values) {
      final target = find.byKey(Key('care360-plus-action-'+destination.name));
      expect(target, findsOneWidget);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(opened.last, destination);
    }
    expect(opened, Care360ProfessionalDestination.values);
    expect(tester.takeException(), isNull);
  });
}
