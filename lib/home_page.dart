import 'dart:async';

import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'results_page.dart';
import 'services/train_service.dart';

class HomePage extends StatefulWidget {
  final bool temaScuro;
  final VoidCallback cambiaTema;

  const HomePage({
    super.key,
    required this.temaScuro,
    required this.cambiaTema,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _partenzaController = TextEditingController();

  final TextEditingController _arrivoController = TextEditingController();

  Timer? _partenzaDebounce;
  Timer? _arrivoDebounce;
  int _partenzaRequest = 0;
  int _arrivoRequest = 0;
  bool _caricamentoPartenza = false;
  bool _caricamentoArrivo = false;
  bool _errorePartenza = false;
  bool _erroreArrivo = false;
  List<StationSuggestion> _suggerimentiPartenza = const [];
  List<StationSuggestion> _suggerimentiArrivo = const [];
  StationSuggestion? _stazionePartenza;
  StationSuggestion? _stazioneArrivo;

  late DateTime _dataOraPartenza;

  @override
  void initState() {
    super.initState();

    final adesso = DateTime.now().add(const Duration(minutes: 5));

    _dataOraPartenza = DateTime(
      adesso.year,
      adesso.month,
      adesso.day,
      adesso.hour,
      adesso.minute,
    );
  }

  @override
  void dispose() {
    _partenzaController.dispose();
    _arrivoController.dispose();
    _partenzaDebounce?.cancel();
    _arrivoDebounce?.cancel();
    super.dispose();
  }

  void _onStazioneModificata(String testo, {required bool partenza}) {
    final selezionata = partenza ? _stazionePartenza : _stazioneArrivo;

    if (selezionata != null && selezionata.name != testo.trim()) {
      if (partenza) {
        _stazionePartenza = null;
      } else {
        _stazioneArrivo = null;
      }
    }

    final richiesta = partenza ? ++_partenzaRequest : ++_arrivoRequest;
    final timer = partenza ? _partenzaDebounce : _arrivoDebounce;
    timer?.cancel();

    setState(() {
      if (partenza) {
        _suggerimentiPartenza = const [];
        _errorePartenza = false;
        _caricamentoPartenza = testo.trim().length >= 2;
      } else {
        _suggerimentiArrivo = const [];
        _erroreArrivo = false;
        _caricamentoArrivo = testo.trim().length >= 2;
      }
    });

    final controller = partenza ? _partenzaController : _arrivoController;
    final query = controller.text.trim();
    if (query.length < 2) {
      return;
    }

    final nuovoTimer = Timer(const Duration(milliseconds: 300), () {
      _caricaSuggerimenti(query, partenza: partenza, richiesta: richiesta);
    });
    if (partenza) {
      _partenzaDebounce = nuovoTimer;
    } else {
      _arrivoDebounce = nuovoTimer;
    }
  }

  Future<void> _caricaSuggerimenti(
    String query, {
    required bool partenza,
    required int richiesta,
  }) async {
    try {
      final suggerimenti = await TrainService.suggestStazioni(query);
      if (!mounted || !_richiestaCorrente(partenza, richiesta, query)) return;

      setState(() {
        if (partenza) {
          _suggerimentiPartenza = suggerimenti;
          _caricamentoPartenza = false;
        } else {
          _suggerimentiArrivo = suggerimenti;
          _caricamentoArrivo = false;
        }
      });
    } catch (_) {
      if (!mounted || !_richiestaCorrente(partenza, richiesta, query)) return;

      setState(() {
        if (partenza) {
          _errorePartenza = true;
          _caricamentoPartenza = false;
        } else {
          _erroreArrivo = true;
          _caricamentoArrivo = false;
        }
      });
    }
  }

  bool _richiestaCorrente(bool partenza, int richiesta, String query) {
    final controller = partenza ? _partenzaController : _arrivoController;
    return (partenza ? _partenzaRequest : _arrivoRequest) == richiesta &&
        controller.text.trim() == query;
  }

  void _selezionaStazione(
    StationSuggestion stazione, {
    required bool partenza,
  }) {
    final controller = partenza ? _partenzaController : _arrivoController;
    if (partenza) {
      _partenzaDebounce?.cancel();
      _partenzaRequest++;
    } else {
      _arrivoDebounce?.cancel();
      _arrivoRequest++;
    }

    setState(() {
      controller.text = stazione.name;
      if (partenza) {
        _stazionePartenza = stazione;
        _suggerimentiPartenza = const [];
        _caricamentoPartenza = false;
        _errorePartenza = false;
      } else {
        _stazioneArrivo = stazione;
        _suggerimentiArrivo = const [];
        _caricamentoArrivo = false;
        _erroreArrivo = false;
      }
    });
    FocusScope.of(context).unfocus();
  }

  Widget _campoStazione({
    required bool partenza,
    required String label,
    required String hint,
    required IconData icon,
    required TextInputAction action,
    bool inviaRicerca = false,
  }) {
    final controller = partenza ? _partenzaController : _arrivoController;
    final suggerimenti = partenza ? _suggerimentiPartenza : _suggerimentiArrivo;
    final caricamento = partenza ? _caricamentoPartenza : _caricamentoArrivo;
    final errore = partenza ? _errorePartenza : _erroreArrivo;
    final selezionata = partenza ? _stazionePartenza : _stazioneArrivo;
    final nessunRisultato =
        controller.text.trim().length >= 2 &&
        !caricamento &&
        !errore &&
        suggerimenti.isEmpty &&
        selezionata?.name != controller.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          textCapitalization: TextCapitalization.words,
          textInputAction: action,
          onChanged: (testo) =>
              _onStazioneModificata(testo, partenza: partenza),
          onSubmitted: inviaRicerca ? (_) => _cercaTreni() : null,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon),
          ),
        ),
        if (caricamento)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
        if (errore)
          const Padding(
            padding: EdgeInsets.only(left: 12, top: 8),
            child: Text(
              'Suggerimenti non disponibili. Verifica la connessione.',
              style: TextStyle(color: AppTheme.error, fontSize: 12),
            ),
          ),
        if (nessunRisultato)
          const Padding(
            padding: EdgeInsets.only(left: 12, top: 8),
            child: Text(
              'Nessuna stazione trovata.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        if (suggerimenti.isNotEmpty)
          Card(
            margin: const EdgeInsets.only(top: 6),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final suggerimento in suggerimenti)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.train_outlined),
                    title: Text(suggerimento.name),
                    onTap: () =>
                        _selezionaStazione(suggerimento, partenza: partenza),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // Cerca i treni inseriti dall'utente
  void _cercaTreni() {
    final partenza = _partenzaController.text.trim();
    final arrivo = _arrivoController.text.trim();

    if (partenza.isEmpty || arrivo.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inserisci entrambe le stazioni.')),
      );
      return;
    }

    if (partenza.toLowerCase() == arrivo.toLowerCase()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scegli due stazioni differenti.')),
      );
      return;
    }

    if (_dataOraPartenza.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleziona una data e un orario futuri.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultsPage(
          partenza: partenza,
          arrivo: arrivo,
          dataOraPartenza: _dataOraPartenza,
          partenzaId: _stazionePartenza?.id,
          arrivoId: _stazioneArrivo?.id,
        ),
      ),
    );
  }

  // Seleziona la data del viaggio
  Future<void> _selezionaData() async {
    final oggi = DateUtils.dateOnly(DateTime.now());

    final data = await showDatePicker(
      context: context,
      initialDate: DateUtils.dateOnly(_dataOraPartenza).isBefore(oggi)
          ? oggi
          : DateUtils.dateOnly(_dataOraPartenza),
      firstDate: oggi,
      lastDate: oggi.add(const Duration(days: 365)),
      helpText: 'Seleziona la data di partenza',
      cancelText: 'Annulla',
      confirmText: 'Conferma',
    );

    if (data == null || !mounted) return;

    setState(() {
      _dataOraPartenza = DateTime(
        data.year,
        data.month,
        data.day,
        _dataOraPartenza.hour,
        _dataOraPartenza.minute,
      );
    });
  }

  // Seleziona l'orario del viaggio
  Future<void> _selezionaOrario() async {
    final orario = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dataOraPartenza),
      helpText: 'Seleziona l’orario di partenza',
      cancelText: 'Annulla',
      confirmText: 'Conferma',
    );

    if (orario == null || !mounted) return;

    setState(() {
      _dataOraPartenza = DateTime(
        _dataOraPartenza.year,
        _dataOraPartenza.month,
        _dataOraPartenza.day,
        orario.hour,
        orario.minute,
      );
    });
  }

  // Inverte le stazioni di partenza e arrivo
  void _invertiStazioni() {
    final partenza = _partenzaController.text;

    setState(() {
      _partenzaDebounce?.cancel();
      _arrivoDebounce?.cancel();
      _partenzaRequest++;
      _arrivoRequest++;
      _partenzaController.text = _arrivoController.text;
      _arrivoController.text = partenza;
      final stazionePartenza = _stazionePartenza;
      _stazionePartenza = _stazioneArrivo;
      _stazioneArrivo = stazionePartenza;
      _suggerimentiPartenza = const [];
      _suggerimentiArrivo = const [];
      _caricamentoPartenza = false;
      _caricamentoArrivo = false;
      _errorePartenza = false;
      _erroreArrivo = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colori = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.train_rounded, size: 27),
            SizedBox(width: 10),
            Text(
              'Train App · DEMO',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),

        // Pulsante per cambiare tema
        actions: [
          IconButton(
            tooltip: widget.temaScuro
                ? 'Attiva tema chiaro'
                : 'Attiva tema scuro',
            onPressed: widget.cambiaTema,
            icon: Icon(
              widget.temaScuro
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner iniziale
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryDark, AppTheme.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.train_rounded,
                      color: AppTheme.surface,
                      size: 42,
                    ),
                    SizedBox(height: 18),
                    Text(
                      'Il tuo prossimo\nviaggio inizia qui.',
                      style: TextStyle(
                        color: AppTheme.surface,
                        fontSize: 27,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'MODALITÀ DEMO · Prova la ricerca con dati locali '
                      'di esempio.',
                      style: TextStyle(
                        color: AppTheme.onPrimaryMuted,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Text(
                'Dove vuoi andare?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),

              const SizedBox(height: 8),

              const Text('Inserisci le stazioni di partenza e di arrivo.'),

              const SizedBox(height: 20),

              // Modulo di ricerca
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      _campoStazione(
                        partenza: true,
                        label: 'Stazione di partenza',
                        hint: 'Es. Torino Porta Nuova',
                        icon: Icons.trip_origin_rounded,
                        action: TextInputAction.next,
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton.filledTonal(
                          onPressed: _invertiStazioni,
                          tooltip: 'Inverti le stazioni',
                          icon: const Icon(Icons.swap_vert_rounded),
                        ),
                      ),

                      _campoStazione(
                        partenza: false,
                        label: 'Stazione di arrivo',
                        hint: 'Es. Milano Centrale',
                        icon: Icons.location_on_outlined,
                        action: TextInputAction.done,
                        inviaRicerca: true,
                      ),

                      const SizedBox(height: 16),

                      // Data e orario
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _selezionaData,
                              icon: const Icon(Icons.calendar_today_outlined),
                              label: Text(
                                MaterialLocalizations.of(context)
                                    .formatMediumDate(_dataOraPartenza),
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 52),
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _selezionaOrario,
                              icon: const Icon(Icons.schedule_rounded),
                              label: Text(
                                MaterialLocalizations.of(context)
                                    .formatTimeOfDay(
                                      TimeOfDay.fromDateTime(_dataOraPartenza),
                                    ),
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 52),
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Pulsante di ricerca
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _cercaTreni,
                          icon: const Icon(Icons.search_rounded),
                          label: const Text('Cerca treni'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Nota informativa leggibile in entrambi i temi
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 19,
                    color: AppTheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Modalità DEMO offline: stazioni, itinerari e orari '
                      'sono esempi fittizi. Non rappresentano servizi reali; '
                      'dati live e ritardi non vengono consultati.',
                      style: TextStyle(
                        color: colori.onSurfaceVariant,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
