import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'services/train_service.dart';

const String _messaggioTrattaNonDisponibile =
    'Non sono presenti itinerari per questa tratta. '
    'Controlla i nomi delle stazioni e riprova.';

class ResultsPage extends StatefulWidget {
  final String partenza;
  final String arrivo;
  final DateTime dataOraPartenza;
  final String? partenzaId;
  final String? arrivoId;

  const ResultsPage({
    super.key,
    required this.partenza,
    required this.arrivo,
    required this.dataOraPartenza,
    this.partenzaId,
    this.arrivoId,
  });

  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  late Future<List<TrainJourney>> _risultati;

  @override
  void initState() {
    super.initState();
    _cerca();
  }

  void _cerca() {
    _risultati = TrainService.cercaTreni(
      widget.partenza,
      widget.arrivo,
      dataOraPartenza: widget.dataOraPartenza,
      partenzaId: widget.partenzaId,
      arrivoId: widget.arrivoId,
    );
  }

  void _riprova() {
    setState(_cerca);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: AppTheme.surface,
        leading: IconButton(
          tooltip: 'Torna alla home',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surface.withValues(alpha: 0.14),
            foregroundColor: AppTheme.surface,
          ),
        ),
        title: const Text(
          'Risultati della ricerca',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: FutureBuilder<List<TrainJourney>>(
        future: _risultati,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 18),
                  Text('Sto cercando gli itinerari...'),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            final stazioneNonTrovata =
                snapshot.error is StationNotFoundException;

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      stazioneNonTrovata
                          ? Icons.location_off_outlined
                          : Icons.cloud_off_outlined,
                      size: 58,
                      color: AppTheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      stazioneNonTrovata
                          ? 'Stazione non trovata'
                          : 'Ricerca non riuscita',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      stazioneNonTrovata
                          ? _messaggioTrattaNonDisponibile
                          : 'Non è stato possibile generare gli itinerari '
                                'demo. Riprova.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _riprova,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Riprova'),
                    ),
                  ],
                ),
              ),
            );
          }

          final treni = snapshot.data ?? [];

          if (treni.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.train_outlined,
                      size: 58,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Nessun itinerario trovato',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      _messaggioTrattaNonDisponibile,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _riprova,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Cerca di nuovo'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.primary),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: AppTheme.primaryDark,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'MODALITÀ DEMO: itinerari e orari sono generati '
                        'localmente e non sono reali. Nessun dato live o '
                        'ritardo viene consultato.',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${widget.partenza} → ${widget.arrivo}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Partenza dal ${MaterialLocalizations.of(context).formatMediumDate(widget.dataOraPartenza)} '
                'dalle ${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(widget.dataOraPartenza))}',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 8),
              Text(
                '${treni.length} itinerari trovati',
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              for (final treno in treni) _TrainCard(treno: treno),
              const SizedBox(height: 12),
              const Text(
                'Dati dimostrativi locali. Non usare per pianificare '
                'un viaggio reale.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TrainCard extends StatelessWidget {
  final TrainJourney treno;

  const _TrainCard({required this.treno});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: colorScheme.surface,
      elevation: 1,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.08),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.train_rounded,
                    color: AppTheme.primaryDark,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    treno.company,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _JourneyBadge(
                  label: switch (treno.transfers) {
                    0 => 'Diretto',
                    1 => '1 cambio',
                    _ => '${treno.transfers} cambi',
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _StationTime(
                    etichetta: 'PARTENZA',
                    orario: treno.departureTime,
                    stazione: treno.departure,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 14, left: 8, right: 8),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: AppTheme.primary,
                    size: 20,
                  ),
                ),
                Expanded(
                  child: _StationTime(
                    etichetta: 'ARRIVO',
                    orario: treno.arrivalTime,
                    stazione: treno.arrival,
                    allineamento: CrossAxisAlignment.end,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 17,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    treno.duration,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${treno.legs.length} '
                  '${treno.legs.length == 1 ? 'tratta' : 'tratte'}',
                  style: const TextStyle(
                    color: AppTheme.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          _avvisoDemo(colorScheme, treno.isDemo),
          if (treno.legs.isNotEmpty)
            Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                visualDensity: VisualDensity.compact,
                leading: const Icon(
                  Icons.route_rounded,
                  color: AppTheme.primaryDark,
                  size: 20,
                ),
                title: const Text(
                  'Dettagli del viaggio',
                  style: TextStyle(
                    color: AppTheme.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  for (var i = 0; i < treno.legs.length; i++)
                    _LegDetails(tratta: treno.legs[i], numero: i + 1),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _avvisoDemo(ColorScheme colorScheme, bool isDemo) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppTheme.primaryDark),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              isDemo
                  ? 'DEMO · Orario di esempio; nessun dato live o ritardo reale.'
                  : 'Dati live non disponibili.',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegDetails extends StatelessWidget {
  final TrainLeg tratta;
  final int numero;

  const _LegDetails({required this.tratta, required this.numero});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWarm,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Tratta $numero · ${tratta.type}',
                  style: const TextStyle(
                    color: AppTheme.primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (tratta.trainNumber != null)
                Text(
                  tratta.trainNumber!,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            tratta.line,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${tratta.departureTime}  ${tratta.departure}\n'
            '${tratta.arrivalTime}  ${tratta.arrival}',
            style: const TextStyle(color: AppTheme.textPrimary, height: 1.5),
          ),
          const SizedBox(height: 2),
          Text(
            tratta.company,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _JourneyBadge extends StatelessWidget {
  final String label;

  const _JourneyBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primarySoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.primaryDark,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _StationTime extends StatelessWidget {
  final String etichetta;
  final String orario;
  final String stazione;
  final CrossAxisAlignment allineamento;

  const _StationTime({
    required this.etichetta,
    required this.orario,
    required this.stazione,
    this.allineamento = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: allineamento,
      children: [
        Text(
          etichetta,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          orario,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: colorScheme.onSurface,
            fontSize: 25,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          stazione,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: allineamento == CrossAxisAlignment.end
              ? TextAlign.end
              : TextAlign.start,
          style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
