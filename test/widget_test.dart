import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:familysafecircle/core/theme/halo_theme.dart';

void main() {
  testWidgets('Halo theme renders without Firebase', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: HaloTheme.light(),
        home: const Scaffold(
          body: Center(child: Text('FamilySafeCircle')),
        ),
      ),
    );

    expect(find.text('FamilySafeCircle'), findsOneWidget);
  });
}
