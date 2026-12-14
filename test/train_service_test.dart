import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_train/services/train_service.dart';

void main() {
  test('station suggestions come from the local demo list', () async {
    final suggestions = await TrainService.suggestStazioni('Milano');

    expect(
      suggestions.map((station) => station.name),
      containsAll(['Milano Centrale', 'Milano Rogoredo']),
    );
    expect(suggestions, everyElement(isA<StationSuggestion>()));
  });

  test('short queries do not return station suggestions', () async {
    expect(await TrainService.suggestStazioni('M'), isEmpty);
  });

  test('search returns clearly marked fictional demo itineraries', () async {
    final departure = DateTime(2030, 1, 1, 10);
    final journeys = await TrainService.cercaTreni(
      'Milano Centrale',
      'Roma Termini',
      dataOraPartenza: departure,
      partenzaId: 'demo:milano-centrale',
      arrivoId: 'demo:roma-termini',
    );

    expect(journeys, hasLength(2));
    expect(journeys.every((journey) => journey.isDemo), isTrue);
    expect(
      journeys.map((journey) => journey.company),
      everyElement(equals('Servizio dimostrativo')),
    );
    expect(journeys.first.departureTime, '10:00');
    expect(journeys.first.arrivalTime, '10:56');
    expect(journeys.first.transfers, 0);
    expect(journeys.last.transfers, 1);
    expect(journeys.last.legs, hasLength(2));
    expect(
      journeys.expand((journey) => journey.legs),
      everyElement(
        predicate<TrainLeg>(
          (leg) => leg.trainNumber?.startsWith('DEMO-') ?? false,
        ),
      ),
    );
  });

  test(
    'search rejects unknown stations instead of querying a remote service',
    () async {
      await expectLater(
        TrainService.cercaTreni(
          'Stazione non presente',
          'Roma Termini',
          partenzaId: null,
          arrivoId: 'demo:roma-termini',
        ),
        throwsA(isA<StationNotFoundException>()),
      );
    },
  );

  test('search rejects identical stations', () async {
    await expectLater(
      TrainService.cercaTreni(
        'Milano Centrale',
        'Milano Centrale',
        partenzaId: 'demo:milano-centrale',
        arrivoId: 'demo:milano-centrale',
      ),
      throwsException,
    );
  });
}
