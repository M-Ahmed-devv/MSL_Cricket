// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:msl_cricket/app_router.dart';
import 'package:msl_cricket/screens/home/home.dart';

void main() {
  test('App starts at the login route', () {
    expect(appRouter.routeInformationProvider.value.uri.path, '/login');
  });

  testWidgets('Home screen shows the Figma dashboard actions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump();

    expect(find.text('Cricket Scoring'), findsOneWidget);
    expect(find.text('Tournament'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Live Scoring'), findsOneWidget);
    expect(find.text('Records'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
