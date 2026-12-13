import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tugaslocaventure/main.dart';

void main() {
  testWidgets('shows the Cianjur tourism data form and tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('LocaVenture'), findsOneWidget);
    expect(find.text('Wisata Lokal Cianjur'), findsOneWidget);
    expect(find.text('Data'), findsOneWidget);
    expect(find.text('List Data'), findsOneWidget);
    expect(find.text('Tambah informasi wisata'), findsOneWidget);
    expect(find.byKey(const ValueKey('namaWisata')), findsOneWidget);
  });

  testWidgets('adds a tourism destination to the list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(
      find.byKey(const ValueKey('namaWisata')),
      'Curug Test',
    );
    await tester.enterText(
      find.byKey(const ValueKey('lokasiWisata')),
      'Cianjur',
    );
    await tester.tap(find.byKey(const ValueKey('saveWisata')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('List Data'));
    await tester.pumpAndSettle();

    expect(find.text('Curug Test'), findsOneWidget);
    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.byTooltip('Edit Kebun Raya Cibodas'), findsOneWidget);
  });
}
