# Train App DEMO

**Train App DEMO** è un progetto dimostrativo e didattico realizzato con
Flutter. I dati mostrati nell'app, inclusi stazioni, orari e itinerari, possono
essere simulati e non devono essere considerati informazioni ferroviarie reali
o aggiornate. L'app non è un servizio ufficiale, non è affiliata né approvata
da Trenitalia, Italo o altri operatori ferroviari.

La versione attuale è **offline e dimostrativa**: usa esclusivamente stazioni
campione e orari generati localmente. Non deve essere usata per pianificare
spostamenti reali.

## Funzionalità disponibili

- Suggerimenti locali per le stazioni, mostrati mentre si digita.
- Selezione e inversione delle stazioni di partenza e arrivo.
- Selezione della data e dell'ora.
- Risultati dimostrativi con itinerario diretto o con un cambio e dettaglio
  delle tratte.
- Tema chiaro e scuro.
- Interfaccia adattata alle piattaforme Flutter supportate.

Le schermate iniziale e dei risultati identificano esplicitamente la modalità
**DEMO**. Tutti gli orari e gli itinerari mostrati sono fittizi. Non vengono
mostrati né calcolati ritardi, stati “in orario” o partenze reali.

## Modalità offline e fonti esterne

La ricerca usa un elenco locale e statico di nomi di stazione, definito in
`lib/services/train_service.dart`. I nomi sono etichette di esempio e non
attestano la disponibilità di un collegamento. I viaggi sono esempi generati
dal codice e non derivano da un orario ferroviario. L'app non effettua
richieste HTTP, geolocalizzazione, tracciamento o chiamate automatiche a
servizi esterni. Anche i collegamenti all'acquisto dei biglietti sono stati
rimossi.

Le integrazioni precedenti sono state disattivate:

- **Transitous e OpenStreetMap:** non sono usati da questa versione. Prima di
  riattivarli occorre seguire la [policy Transitous](https://transitous.org/api/),
  inclusi pubblicazione open source, uso non commerciale, User-Agent e
  attribuzione visibile, oltre ai termini delle singole fonti e alle
  [condizioni OSM](https://www.openstreetmap.org/copyright). La policy
  Transitous non richiede che il repository resti privato.
- **ViaggiaTreno:** l'integrazione precedente utilizzava un endpoint non
  documentato per il quale non è stata verificata un'autorizzazione o una
  licenza d'uso. Le relative chiamate e le eccezioni di rete sono state
  rimosse.
- I riferimenti funzionali a Trenitalia/Trenord e i link ai rispettivi siti
  sono stati rimossi dall'app demo per evitare di suggerire un'affiliazione.

Una futura riattivazione di dati esterni richiede prima una verifica diretta
delle condizioni e delle autorizzazioni con i rispettivi titolari, oltre a
eventuali attribuzioni e licenze dei dataset.

## Tecnologie

- Flutter e Dart.
- Material 3 per componenti e temi.
- Dati demo locali in Dart; nessun backend.
- Icona geometrica provvisoria, creata appositamente per questa copia senza
  immagini di terzi. L'originale generato con Gemini e tutte le sue varianti
  sono esclusi dal repository pubblico; provenienza e limiti dei diritti sono
  descritti in [`ICON_ATTRIBUTION.md`](./ICON_ATTRIBUTION.md).

### Dipendenze e licenze verificate

| Componente | Uso | Licenza verificata |
|---|---|---|
| Flutter SDK / `flutter_test` | Framework e test | BSD 3-Clause |
| `flutter_launcher_icons` 0.14.4 | Strumento di sviluppo per generare icone | MIT |
| `flutter_lints` 6.0.0 | Regole di analisi in sviluppo | BSD 3-Clause |
| Material Icons inclusi tramite Flutter | Sottoinsieme generato per l'interfaccia | Apache-2.0 |
| Roboto | Nessun file Roboto separato nei build Android/Web controllati | SIL Open Font License 1.1, se distribuito |

Material Icons by Google è distribuito sotto
[Apache-2.0](https://github.com/google/material-design-icons/blob/master/LICENSE).
Roboto by Google Fonts è sotto
[SIL Open Font License 1.1](https://github.com/google/fonts/blob/main/ofl/roboto/OFL.txt);
nei build controllati non è stato trovato un file Roboto separato.

Il testo integrale Apache-2.0 è in `LICENSE`; il testo OFL-1.1 è in
`assets/licenses/roboto_ofl_license.txt`. Flutter aggiunge gli avvisi di terze
parti ai build Android e Web come `NOTICES.Z` e `NOTICES`: conservarli quando
si distribuisce l'app. I testi degli asset non sono mostrati in una schermata
dell'app.

Le versioni delle dipendenze Dart sono registrate in `pubspec.lock`; il
riepilogo delle licenze dirette e transitive è in
[`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md). `sky_engine` contiene
più avvisi di terze parti e non ha una sola licenza applicabile a tutti i
suoi componenti.

### Componenti nativi Android e toolchain

La build Android usa Gradle 9.3.1, Android Gradle Plugin 9.1.1 e Kotlin
Android plugin 2.4.0 come strumenti di build (non librerie runtime). Le
dipendenze native runtime e le fonti dei relativi metadati/licenze sono
documentate in [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md).
Flutter include gli avvisi dell'engine e dei pacchetti nei build.

I registranti plugin nativi correnti sono vuoti: non risultano plugin
applicativi Android aggiuntivi. Le dipendenze di build Gradle non sono
dipendenze runtime distribuite con l'app. Le licenze native vanno ricontrollate
se si aggiornano Flutter, Gradle, AGP, Kotlin o le dipendenze risolte.

## Licenza del progetto e aspetti da verificare

Il codice originale del progetto è licenziato sotto Apache-2.0; vedere
[`LICENSE`](./LICENSE) e [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md).
Le librerie e le risorse di terze parti restano soggette alle rispettive
licenze e condizioni; non sono concesse sotto Apache-2.0 dal progetto.
L'icona provvisoria attuale è un disegno geometrico locale. L'immagine
precedentemente generata con Gemini e tutte le sue varianti sono state
rimosse da questa copia pubblica e conservate in un backup locale esterno;
i relativi termini e diritti non sono stati verificati. Vedere
[`ICON_ATTRIBUTION.md`](./ICON_ATTRIBUTION.md).

Da verificare prima di qualsiasi distribuzione non dimostrativa:

1. La titolarità dei contributi e i diritti sull'icona prima di distribuire
   l'app completa o licenziare quelle immagini.
2. Le condizioni aggiornate di Transitous, delle singole fonti e di
   OpenStreetMap prima di riattivare servizi o dati esterni.
3. I termini e l'autorizzazione del titolare del servizio ViaggiaTreno per
   qualsiasi eventuale accesso automatizzato.
4. Le licenze native e gli avvisi generati dopo aggiornamenti di Flutter,
   Gradle, AGP, Kotlin o delle dipendenze risolte.

Queste note documentano le verifiche effettuate, ma non costituiscono parere
legale né certificano la conformità legale del progetto.

## Requisiti e avvio

Serve Flutter installato con una versione di Dart compatibile con il vincolo
indicato in `pubspec.yaml`.

```powershell
flutter pub get
flutter run
```

La demo non necessita di una connessione Internet durante l'esecuzione.

## Test e controlli

```powershell
flutter test
flutter analyze
```

## Build

APK Android release:

```powershell
flutter build apk --release
```

Percorso del file generato:

```text
build\app\outputs\flutter-apk\app-release.apk
```

Build web:

```powershell
flutter build web --release
```

## Struttura del progetto

```text
lib/
  main.dart                 Avvio dell'app e selezione del tema
  app_theme.dart            Tema chiaro e scuro
  home_page.dart            Ricerca e suggerimenti locali
  results_page.dart         Risultati e avvisi DEMO
  services/
    train_service.dart      Dati demo e generazione degli itinerari
assets/images/
  train_app_demo_placeholder.png  Icona geometrica provvisoria della demo
test/
  train_service_test.dart   Test di ricerca e dati demo offline
  widget_test.dart          Test della schermata iniziale
```
