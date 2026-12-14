import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_train/main.dart';
import 'package:flutter_application_train/results_page.dart';

void main() {
  testWidgets('home page renders and shows validation errors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TrainApp());

    expect(find.text('Il tuo prossimo\nviaggio inizia qui.'), findsOneWidget);
    expect(find.text('Cerca treni'), findsOneWidget);
    expect(find.textContaining('MODALITÀ DEMO'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.ensureVisible(find.text('Cerca treni'));
    await tester.tap(find.text('Cerca treni'));
    await tester.pumpAndSettle();

    expect(find.text('Inserisci entrambe le stazioni.'), findsOneWidget);
  });

  testWidgets('search rejects identical stations', (WidgetTester tester) async {
    await tester.pumpWidget(const TrainApp());

    await tester.enterText(find.byType(TextField).at(0), 'Torino');
    await tester.enterText(find.byType(TextField).at(1), 'Torino');

    await tester.ensureVisible(find.text('Cerca treni'));
    await tester.tap(find.text('Cerca treni'));
    await tester.pumpAndSettle();

    expect(find.text('Scegli due stazioni differenti.'), findsOneWidget);
  });

  testWidgets('results clearly identify local sample itineraries as demo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ResultsPage(
          partenza: 'Milano Centrale',
          arrivo: 'Roma Termini',
          dataOraPartenza: DateTime(2030, 1, 1, 10),
          partenzaId: 'demo:milano-centrale',
          arrivoId: 'demo:roma-termini',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('MODALITÀ DEMO:'), findsOneWidget);
    expect(
      find.textContaining('DEMO · Orario di esempio'),
      findsAtLeastNWidgets(1),
    );
    expect(find.textContaining('Ritardo +'), findsNothing);
  });
}
