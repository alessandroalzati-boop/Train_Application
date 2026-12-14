class StationNotFoundException implements Exception {
  const StationNotFoundException();

  @override
  String toString() => 'Stazione non disponibile nella demo.';
}

class StationSuggestion {
  final String id;
  final String name;

  const StationSuggestion({required this.id, required this.name});
}

class TrainJourney {
  final String company;
  final String departure;
  final String arrival;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final int transfers;
  final List<TrainLeg> legs;
  final DateTime departureAt;
  final bool isDemo;

  const TrainJourney({
    required this.company,
    required this.departure,
    required this.arrival,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.transfers,
    required this.legs,
    required this.departureAt,
    this.isDemo = true,
  });
}

class TrainLeg {
  final String type;
  final String line;
  final String? trainNumber;
  final String company;
  final String departure;
  final String arrival;
  final String departureTime;
  final String arrivalTime;
  final DateTime departureAt;

  const TrainLeg({
    required this.type,
    required this.line,
    required this.company,
    required this.departure,
    required this.arrival,
    required this.departureTime,
    required this.arrivalTime,
    required this.departureAt,
    this.trainNumber,
  });
}

class TrainService {
  static const String _demoOperator = 'Servizio dimostrativo';

  static const List<StationSuggestion> _stazioniDemo = [
    StationSuggestion(id: 'demo:milano-centrale', name: 'Milano Centrale'),
    StationSuggestion(id: 'demo:milano-rogoredo', name: 'Milano Rogoredo'),
    StationSuggestion(
      id: 'demo:torino-porta-nuova',
      name: 'Torino Porta Nuova',
    ),
    StationSuggestion(id: 'demo:roma-termini', name: 'Roma Termini'),
    StationSuggestion(
      id: 'demo:firenze-santa-maria-novella',
      name: 'Firenze Santa Maria Novella',
    ),
    StationSuggestion(id: 'demo:bologna-centrale', name: 'Bologna Centrale'),
    StationSuggestion(
      id: 'demo:genova-piazza-principe',
      name: 'Genova Piazza Principe',
    ),
  ];

  static Future<List<StationSuggestion>> suggestStazioni(String query) async {
    final testo = _normalizza(query);
    if (testo.length < 2) return const [];

    return _stazioniDemo
        .where((stazione) => _normalizza(stazione.name).contains(testo))
        .take(8)
        .toList(growable: false);
  }

  static Future<List<TrainJourney>> cercaTreni(
    String partenza,
    String arrivo, {
    DateTime? dataOraPartenza,
    String? partenzaId,
    String? arrivoId,
  }) async {
    if (partenza.trim().isEmpty || arrivo.trim().isEmpty) {
      throw Exception('Inserisci entrambe le stazioni.');
    }

    final stazionePartenza = _trovaStazione(partenza, partenzaId);
    final stazioneArrivo = _trovaStazione(arrivo, arrivoId);

    if (stazionePartenza == null || stazioneArrivo == null) {
      throw const StationNotFoundException();
    }
    if (stazionePartenza.id == stazioneArrivo.id) {
      throw Exception(
        'Partenza e arrivo devono essere due stazioni differenti.',
      );
    }

    final partenzaRichiesta = dataOraPartenza ?? DateTime.now();
    return [
      _creaViaggioDiretto(stazionePartenza, stazioneArrivo, partenzaRichiesta),
      _creaViaggioConCambio(
        stazionePartenza,
        stazioneArrivo,
        partenzaRichiesta.add(const Duration(minutes: 15)),
      ),
    ];
  }

  static StationSuggestion? _trovaStazione(String nome, String? id) {
    for (final stazione in _stazioniDemo) {
      if (id != null && stazione.id == id) return stazione;
    }

    final nomeNormalizzato = _normalizza(nome);
    for (final stazione in _stazioniDemo) {
      if (_normalizza(stazione.name) == nomeNormalizzato) return stazione;
    }
    return null;
  }

  static TrainJourney _creaViaggioDiretto(
    StationSuggestion partenza,
    StationSuggestion arrivo,
    DateTime partenzaAt,
  ) {
    const durata = Duration(minutes: 56);
    final arrivoAt = partenzaAt.add(durata);
    final tratta = _creaTratta(
      partenza: partenza.name,
      arrivo: arrivo.name,
      partenzaAt: partenzaAt,
      arrivoAt: arrivoAt,
      numero: 'DEMO-01',
      linea: 'Treno dimostrativo diretto',
    );

    return TrainJourney(
      company: _demoOperator,
      departure: partenza.name,
      arrival: arrivo.name,
      departureTime: _ora(partenzaAt),
      arrivalTime: _ora(arrivoAt),
      duration: _durata(durata),
      transfers: 0,
      legs: [tratta],
      departureAt: partenzaAt,
    );
  }

  static TrainJourney _creaViaggioConCambio(
    StationSuggestion partenza,
    StationSuggestion arrivo,
    DateTime partenzaAt,
  ) {
    const primaDurata = Duration(minutes: 32);
    const attesa = Duration(minutes: 8);
    const secondaDurata = Duration(minutes: 41);
    final cambioAt = partenzaAt.add(primaDurata);
    final secondaPartenzaAt = cambioAt.add(attesa);
    final arrivoAt = secondaPartenzaAt.add(secondaDurata);
    const interscambio = 'Stazione di cambio DEMO';
    final primaTratta = _creaTratta(
      partenza: partenza.name,
      arrivo: interscambio,
      partenzaAt: partenzaAt,
      arrivoAt: cambioAt,
      numero: 'DEMO-02A',
      linea: 'Tratta dimostrativa 1',
    );
    final secondaTratta = _creaTratta(
      partenza: interscambio,
      arrivo: arrivo.name,
      partenzaAt: secondaPartenzaAt,
      arrivoAt: arrivoAt,
      numero: 'DEMO-02B',
      linea: 'Tratta dimostrativa 2',
    );
    final durata = arrivoAt.difference(partenzaAt);

    return TrainJourney(
      company: _demoOperator,
      departure: partenza.name,
      arrival: arrivo.name,
      departureTime: _ora(partenzaAt),
      arrivalTime: _ora(arrivoAt),
      duration: _durata(durata),
      transfers: 1,
      legs: [primaTratta, secondaTratta],
      departureAt: partenzaAt,
    );
  }

  static TrainLeg _creaTratta({
    required String partenza,
    required String arrivo,
    required DateTime partenzaAt,
    required DateTime arrivoAt,
    required String numero,
    required String linea,
  }) {
    return TrainLeg(
      type: 'Tratta DEMO',
      line: linea,
      trainNumber: numero,
      company: _demoOperator,
      departure: partenza,
      arrival: arrivo,
      departureTime: _ora(partenzaAt),
      arrivalTime: _ora(arrivoAt),
      departureAt: partenzaAt,
    );
  }

  static String _normalizza(String testo) => testo.trim().toLowerCase();

  static String _ora(DateTime dataOra) =>
      '${dataOra.hour.toString().padLeft(2, '0')}:'
      '${dataOra.minute.toString().padLeft(2, '0')}';

  static String _durata(Duration durata) {
    final ore = durata.inHours;
    final minuti = durata.inMinutes.remainder(60);
    return ore == 0 ? '$minuti min' : '$ore h $minuti min';
  }
}
