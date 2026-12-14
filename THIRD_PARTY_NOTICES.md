# Third-party notices

This file documents the third-party software and assets identified in the
current Train App DEMO source and the existing Android release build. The
resolved dependency versions can change when Flutter or Gradle dependencies
are updated; review the corresponding package notices for every release.

## Project license scope

The original project source code is licensed under Apache-2.0; see [LICENSE](./LICENSE).
This grant does not cover third-party dependencies or materials. The former
Gemini-generated application icon and its platform variants are excluded from
this public copy; their provenance and the limits of what is known about reuse
rights are documented in [ICON_ATTRIBUTION.md](./ICON_ATTRIBUTION.md).

## Application data and services

The checked app source uses local demonstration stations and generated
itineraries. It does not call Transitous, OpenStreetMap, ViaggiaTreno, or
other remote data services. No OSM data or map tiles are bundled.

If a later version reintroduces Transitous, its current [API policy](https://transitous.org/api/)
requires a publicly available open-source project, non-commercial use,
identifying User-Agent/contact information, and visible attribution linking to
the [Transitous source list](https://transitous.org/sources/). Its data sources
may carry different terms. OpenStreetMap data is under ODbL 1.0; attribution
and tile-server requirements are described in the official
[copyright and license page](https://www.openstreetmap.org/copyright) and
[tile usage policy](https://operations.osmfoundation.org/policies/tiles/).
These services are not used by the current app.

## Images, icons and fonts

### Material Icons

The app uses the Flutter Material Icons font subset, generated from the glyphs
used by the app. The upstream [Google Material Icons license](https://github.com/google/material-design-icons/blob/master/LICENSE)
is Apache-2.0. The full Apache-2.0 text is in [LICENSE](./LICENSE), which is
also included in the Flutter asset bundle. The text currently retained in
`assets/licenses/materialicons_license.txt` begins with a warning: its
following CC BY 4.0 text is historical and is **not** the license for Material
Icons.

### Roboto

Google Fonts' [Roboto license](https://github.com/google/fonts/blob/main/ofl/roboto/OFL.txt)
is SIL Open Font License 1.1 (OFL-1.1), not Apache-2.0. The complete OFL text
is in [assets/licenses/roboto_ofl_license.txt](./assets/licenses/roboto_ofl_license.txt).
The existing Android release and Web build artifacts inspected for this
notice do not contain a separate Roboto font file; this notice does not claim
that the app redistributes the font. `assets/licenses/roboto_license.txt`
retains the Apache-2.0 text for other Apache-licensed components and is
explicitly marked as not being Roboto's font license.

### Application icon and launch images

`assets/images/train_app_demo_placeholder.png` is the configured source for
the current Android, iOS, macOS, Web, and Windows app-icon variants. It is a
temporary geometric drawing made for this project without third-party image
assets; no separate rights or reuse claim is made here. The former
Gemini-generated source and its variants are not present in this public copy.
Their provenance and the fact that their terms and reuse rights remain
unverified are documented in [ICON_ATTRIBUTION.md](./ICON_ATTRIBUTION.md).

The current platform icon files were regenerated from the placeholder by
`flutter_launcher_icons` 0.14.4. The iOS `LaunchImage` images are separate
blank template images and were not changed.

No Gemini image or Gemini-derived platform icon is included in the repository
staging.

## Dart and Flutter packages

Versions below are those resolved in `pubspec.lock`. The package licenses were
checked from the `LICENSE` files in the exact resolved package sources. These
are package licenses, not a license grant for this project.

| License | Packages |
|---|---|
| BSD-3-Clause | Flutter SDK `flutter`; `flutter_test` (SDK); `args` 2.7.0; `async` 2.13.1; `boolean_selector` 2.1.2; `characters` 1.4.1; `checked_yaml` 2.0.4; `cli_util` 0.4.2; `collection` 1.19.1; `ffi` 2.2.0; `flutter_lints` 6.0.0; `json_annotation` 4.12.0; `leak_tracker` 11.0.2; `leak_tracker_flutter_testing` 3.0.10; `leak_tracker_testing` 3.0.2; `lints` 6.1.0; `listen` 1.0.1; `matcher` 0.12.20; `meta` 1.19.0; `path` 1.9.1; `source_span` 1.10.2; `stack_trace` 1.12.2; `stream_channel` 2.1.4; `string_scanner` 1.4.1; `term_glyph` 1.2.2; `test_api` 0.7.14; `vector_math` 2.4.4; `vm_service` 15.3.0 |
| MIT | `archive` 4.7.1; `flutter_launcher_icons` 0.14.4; `image` 4.13.1; `posix` 6.5.4; `yaml` 3.1.4 |
| Apache-2.0 | `clock` 1.1.3; `fake_async` 1.3.3; `material_color_utilities` 0.13.0 |
| Flutter SDK, multiple notices | `sky_engine` is a Flutter SDK package containing third-party components; use the Flutter-generated notices rather than assigning it one license. |

`flutter_launcher_icons` and `flutter_lints` are development dependencies; the
other non-SDK packages in the lockfile are transitive. The app has no external
Pub runtime dependency beyond the Flutter SDK. Flutter's generated
`NOTICES.Z` (Android) and `NOTICES` (Web) must be retained in distributed
builds; the existing build artifacts contain these files.

## Native Android and Gradle components

The app module does not declare its own native `dependencies {}` block. The
current Android release dependency metadata identifies the Flutter embedding
and engine, AndroidX libraries, Kotlin standard library and annotations,
Kotlin coroutines, ReLinker, Guava ListenableFuture, and JSpecify. The Flutter
embedding and engine carry Flutter's own license and third-party notices;
they must not be treated as a single Apache-2.0 component. The checked Maven
POMs identify Apache-2.0 for the listed AndroidX, Kotlin, coroutines,
ReLinker, Guava ListenableFuture, and JSpecify artifacts. The engine's
third-party notices are generated into `NOTICES.Z`.

The resolved Android artifacts include, among others, Kotlin standard library
2.4.10, Kotlin stdlib jdk7/jdk8 1.8.20, Kotlin annotations 23.0.0, coroutines
1.7.1, AndroidX lifecycle 2.7.0, AndroidX annotation 1.8.1, AndroidX core and
core-ktx 1.13.1, AndroidX arch core 2.2.0, profileinstaller 1.3.1,
concurrent-futures 1.1.0, startup-runtime 1.1.1, tracing 1.2.0, ReLinker
1.4.5, Guava ListenableFuture 1.0, and JSpecify 1.0.0. AndroidX has additional
transitive modules; the exact graph is generated by the Android build and is
not pinned by a Gradle lockfile in this repository.

Build tools are not app runtime libraries: Gradle wrapper 9.3.1, Android
Gradle Plugin 9.1.1, and Kotlin Android plugin 2.4.0 are Apache-2.0. Their
licenses are available from the [Gradle license](https://github.com/gradle/gradle/blob/master/LICENSE),
[Android Gradle Plugin POM](https://dl.google.com/dl/android/maven2/com/android/tools/build/gradle/9.1.1/gradle-9.1.1.pom),
and [Kotlin Gradle Plugin POM](https://repo.maven.apache.org/maven2/org/jetbrains/kotlin/kotlin-gradle-plugin/2.4.0/kotlin-gradle-plugin-2.4.0.pom).

Useful upstream license references:

- [Flutter SDK license](https://github.com/flutter/flutter/blob/master/LICENSE)
- [Kotlin coroutines POM](https://repo.maven.apache.org/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-android/1.7.1/kotlinx-coroutines-android-1.7.1.pom)
- [ReLinker POM](https://repo.maven.apache.org/maven2/com/getkeepsafe/relinker/relinker/1.4.5/relinker-1.4.5.pom)
- [Guava license](https://github.com/google/guava/blob/master/LICENSE)
- [JSpecify POM](https://repo.maven.apache.org/maven2/org/jspecify/jspecify/1.0.0/jspecify-1.0.0.pom)
- [AndroidX Core POM](https://dl.google.com/dl/android/maven2/androidx/core/core/1.13.1/core-1.13.1.pom)

The native component list and versions must be rechecked whenever Flutter,
Gradle, AGP, Kotlin, or the resolved Android dependencies change.
