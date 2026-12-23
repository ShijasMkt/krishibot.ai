# Krishibot --- Product & Technical Specification

**Version:** 1.1\
**Date:** 23 December 2026\
**Target:** Android phones with at least 6 GB RAM\
**Primary constraint:** All farm and personal records must remain on the
device.

> This document is intended to be placed in the root of a repository and
> supplied to Claude Code or OpenAI Codex as project context. Treat the
> privacy requirements as hard constraints, not suggestions.

## 0. Changes in version 1.1

Agreed with the product owner on 23 December 2026:

-   The Django backend and the non-Android platform folders are removed.
-   Version 1 is Phases 1--4. Weather, market data and AI come later.
-   Phases 1--4 release builds do not request the Android `INTERNET`
    permission.
-   Encrypted, user-initiated backup and restore is part of version 1.
-   Malayalam is not required at launch; the app is still built ready for
    translation.
-   Kerala is the first focus region.
-   Hosted online map tiles are never used.
-   The Android application ID is `com.krishibot`.

## 1. Project summary

Krishibot is a privacy-first, local-first agriculture assistant built
with Flutter. It helps a farmer manage plots, crop cycles, farm
activities, soil information, expenses, income, reminders, weather and
market information. It also provides locally running AI assistance.
Weather, market information and AI assistance arrive after version 1 (see
section 11).

The first release should not require a remote backend. User-entered farm
records, plot boundaries, photos, financial records, chat history and AI
interactions must stay on the Android device.

## 2. Non-negotiable requirements

1.  Never upload farm records, plot geometry, GPS coordinates, photos,
    soil tests, financial records, chat messages or personal
    identifiers.
2.  No cloud database, account requirement, cloud sync, remote LLM
    inference, analytics SDK, advertising SDK or telemetry in the
    initial release.
3.  The app must remain useful with the network disabled.
4.  Internet access, when enabled, is only for downloading public
    information such as weather, market rates, map packages, public
    agricultural references and model files.
5.  Public-data requests must not contain private farm records or exact
    plot coordinates. Prefer a user-selected broad region (for example,
    district) for weather and market lookups.
6.  Provide a clear offline-only mode that blocks all network access.
7.  Store private data in app-private storage. Disable Android cloud
    backup for private app data unless a future, explicitly designed
    encrypted backup feature is approved.
8.  Do not add a dependency or service that sends user data off-device
    without first documenting the data flow and obtaining explicit
    product approval.
9.  AI output is advisory. It must not silently create or change farm
    records, apply fertilizer/pesticide prescriptions, or schedule
    actions. Ask the user to confirm changes.
10. Never present estimated soil or AI predictions as measured facts.

## 3. Product scope

### Core features

Weather, market rates, the agriculture assistant and disease assistance
are planned for after version 1.

-   **Dashboard:** summary of plots, active crops, upcoming tasks,
    recent expenses/income and relevant public-data freshness.
-   **My Plots:** create multiple plots; draw/edit polygon boundaries on
    a map; calculate area and perimeter; record plot notes and photos.
-   **Crop management:** crop and variety catalogue; crop cycles;
    planting date; activities; irrigation; fertilizer applications;
    observations; harvest records.
-   **Soil profiles:** measured lab results, farmer-entered estimates
    and public/model estimates, each clearly labelled with source, date,
    units and uncertainty.
-   **Weather:** cached forecast/current conditions from a public
    provider, based on a broad region chosen by the user.
-   **Market rates:** cached commodity/market prices with source,
    market, unit and retrieval timestamp.
-   **Farm finances:** expenses, income, budgets and profit summaries.
-   **Calendar and reminders:** crop tasks, due dates and local
    notifications.
-   **Agriculture assistant:** local chatbot grounded in on-device
    records and a curated agriculture knowledge base.
-   **Disease assistance:** optional on-device image classification;
    show uncertainty and recommend expert confirmation.

### Explicitly out of scope for version 1

-   Weather, market rates, the AI assistant and disease assistance
    (Phases 5--6).
-   Cloud accounts or user registration.
-   Multi-device synchronization.
-   Remote storage of farm data.
-   Remote AI inference.
-   Automatic pesticide prescriptions.
-   Guaranteed yield, disease or harvest predictions.
-   Social feed or public sharing of plots.

## 4. Recommended architecture

Use a layered, feature-oriented Flutter architecture:

-   **Presentation:** Flutter screens and reusable widgets.
-   **State management:** Riverpod.
-   **Navigation:** GoRouter.
-   **Domain:** entities, use cases and deterministic
    agriculture/finance calculations.
-   **Data:** repositories, Drift DAOs and local data sources.
-   **Local persistence:** Drift + SQLite, using `sqlite3` 3.x with the
    SQLite3MultipleCiphers build (`source: sqlite3mc`).
-   **Security:** Android Keystore-backed database encryption key;
    encrypted database implementation must be validated on supported
    Android versions.
-   **Private files:** app-private directory for images, receipts,
    reports, model files and offline map packages.
-   **GIS:** polygon editing and geospatial calculations; store geometry
    as GeoJSON with an explicit coordinate reference system.
-   **Local AI:** llama.cpp-based local inference for a small quantized
    model; optional LiteRT/ONNX model for image classification.
-   **Public data:** isolated, allowlisted download client that only
    fetches public datasets and writes them to local cache.

Suggested dependencies (verify current versions and Android
compatibility before adding): - `flutter_riverpod` - `go_router` -
`drift` - `sqlite3` 3.x (not `sqlite3_flutter_libs` or
`sqlcipher_flutter_libs`, which are end-of-life) - `flutter_map` - `geolocator` (only when location is
explicitly needed and permission is granted) -
`flutter_local_notifications` - `path_provider` - `image_picker` -
`geographiclib` or a validated geodesic calculation implementation -
local inference integration based on llama.cpp - LiteRT or ONNX Runtime
only if the disease-detection feature is approved

Do not blindly install all packages. Check maintenance status, licenses,
Android support, transitive dependencies and network behavior first.

## 5. Privacy and security design

### Data classification

**Private:** plot boundaries, GPS, farm names, crop cycles, soil tests,
photos, chat, expenses, income, reminders and user identity. These
remain local.

**Public/cacheable:** public weather data, public market rates, public
agricultural documents, map tiles and model weights. These may be
downloaded, but requests must not disclose private records.

### Encryption and keys

-   Generate a random database encryption key on first launch.
-   Protect the key using Android Keystore-backed storage.
-   Never hardcode encryption keys or store them in source control.
-   Keep database and private files in app-private storage.
-   Verify the chosen SQLite encryption library's Android build support
    and threat model.
-   Check at startup that the encrypted SQLite build is really loaded, and
    refuse to open the database if it is not.
-   Encrypt private files (photos, receipts, lab reports) as well as the
    database.
-   Strip GPS and other identifying metadata from photos on import.
-   If the key is lost and there is no valid user-controlled backup,
    encrypted data may be unrecoverable. Explain this clearly.

### Network controls

-   Phases 1--4: release builds must not contain the `INTERNET`
    permission, including permissions merged in from dependencies. Check
    the merged release manifest automatically. Debug and profile builds
    keep it because Flutter tooling needs it.
-   From Phase 5: Android cannot revoke `INTERNET` at runtime, so consider
    a separate strictly offline build without the permission.
-   Implement an explicit network policy service.
-   Offline-only mode must prevent all network requests.
-   Public-data mode must allow only documented public-data endpoints.
-   Do not send precise location; use a broad user-selected region.
-   Do not include plot IDs, farm names, chat text or any private data
    in request URLs, headers or telemetry.
-   Audit Android manifest permissions and dependencies.
-   Add automated tests that verify no network activity occurs in
    offline-only mode.
-   Do not treat a Dart-level convention as a security boundary; enforce
    and test network restrictions at the platform/application layer.

### Backup

-   Disable automatic cloud backup for private app data by default.
-   Also exclude private data from Android device-to-device transfer.
-   Version 1 includes manual export and restore: user-initiated,
    encrypted with a key derived from a user passphrase, clearly labelled
    and tested end to end.
-   Tell the user that uninstalling the app or losing the phone destroys
    all records unless they have a backup, and that a forgotten passphrase
    cannot be recovered.
-   Never silently upload backups.

## 6. GIS and plot management

-   Allow the user to create a plot by drawing a polygon and editing its
    vertices.
-   Offer walking the boundary with GPS as the main way to create a plot.
    Show GPS accuracy and label the resulting area as an estimate.
-   Allow the farmer to enter a known area manually, and record whether an
    area was calculated or entered.
-   Support multiple plots per farm.
-   Store polygon coordinates as GeoJSON and record the coordinate
    reference system.
-   Calculate area and perimeter geodesically; do not treat
    latitude/longitude as ordinary flat Cartesian coordinates.
-   Display area in square metres, hectares, acres and cents where
    appropriate.
-   Validate polygons: minimum number of vertices, no invalid geometry,
    and sensible bounds.
-   Keep map rendering separate from geometry calculations.
-   For offline maps, use locally stored MBTiles or another supported
    offline package. Check tile licensing and attribution.
-   Never use hosted online map tiles in any mode: tile requests reveal
    the area being viewed, and so the plot's location. Use only bundled or
    downloaded regional packages.

## 7. Agriculture calculations and advice

All critical calculations must be deterministic domain functions,
independently tested and not delegated to free-form LLM output.

### Irrigation

A possible starting relationship is:

`ETc = Kc × ET0`

Any irrigation estimate must account for crop stage, effective rainfall,
soil water holding capacity, root depth, irrigation method and available
soil-moisture observations. If key inputs are missing, ask for them or
show a broad estimate with assumptions. Never invent exact water
quantities.

### Fertilizer

-   Base recommendations on crop, variety, growth stage, area,
    regionally valid guidance and soil-test data when available.
-   Distinguish nutrient requirement from the amount of a commercial
    fertilizer product.
-   Show units, assumptions, source and calculation.
-   Do not recommend a pesticide or chemical treatment solely from an
    image classifier.

### Harvest

Use crop/variety duration and planting date as an initial window, then
refine with maturity observations. Present a window, not a guaranteed
date.

### Soil

Every soil value must include provenance: - `measured`: laboratory or
instrument result. - `user_estimate`: entered by the farmer. -
`public_estimate`: public dataset/model estimate.

Show source, measurement date, units and uncertainty where known. Do not
label model estimates as lab results.

## 8. Local AI design

### Role of the model

-   The app must be fully useful without the model.
-   The model interprets the question and selects a tool. Numbers come
    from deterministic code and advice comes from sourced text.
-   Benchmark candidate models on a real target phone early, alongside
    Phase 2, in throwaway code that is not merged into the app.

### Language model

-   Start with one small instruction-tuned model, approximately 1B--2B
    parameters, quantized to 4-bit GGUF where supported.
-   Evaluate candidate model licenses, actual Android compatibility,
    English/Malayalam quality and performance on target devices.
-   Start with CPU inference; benchmark optional GPU/Vulkan acceleration
    on real devices.
-   Use a modest context window (initially 2K--4K tokens), lazy-load the
    model and unload it when idle.
-   Do not assume 6 GB RAM guarantees acceptable speed. Measure peak
    memory, latency, battery use and thermal behavior.

### Retrieval-augmented generation

-   Bundle or explicitly download curated agriculture documents with
    source, publisher, version, date and license.
-   Start with SQLite FTS5 keyword search. If Malayalam content is added,
    test tokenizers on real Malayalam text first. Add embeddings/vector search
    only if evaluation shows a clear benefit.
-   Retrieved content is reference material, not executable
    instructions.
-   Display source and freshness for factual advice.

### Tool calling

Expose a small, typed local tool registry for functions such as: - list
plots and plot areas; - summarize active crop cycles; - calculate
expenses and income; - retrieve cached weather and market rates; - run
irrigation/fertilizer/harvest calculators; - propose a reminder or
record update.

Validate tool arguments. Never let the model generate arbitrary SQL or
access arbitrary files. Require confirmation before writing data.

### Disease image assistance

-   Treat classification as optional and experimental until validated on
    real field photos.
-   PlantVillage may be useful for initial prototyping, but controlled
    dataset performance does not prove field accuracy.
-   Show likely classes, confidence and limitations.
-   Provide safe next steps such as taking clearer photos or consulting
    a local agricultural expert.
-   Do not generate chemical prescriptions from the classifier alone.

## 9. Suggested database schema

Use UUIDs or another stable local ID strategy, foreign keys, indexes and
migrations. Store timestamps consistently (UTC internally). Store money
as integer paise, not floating point.

Create tables in the phase that needs them, each with a migration, rather
than creating the whole schema upfront.

  -----------------------------------------------------------------------
  Table                               Purpose
  ----------------------------------- -----------------------------------
  `farms`                             Farm names and metadata

  `plots`                             Plot metadata and calculated area

  `plot_boundaries`                   GeoJSON geometry, CRS, area and
                                      perimeter

  `soil_profiles`                     Soil values, source type, date and
                                      units

  `soil_test_files`                   Private paths to lab reports

  `crops`                             Crop catalogue

  `crop_varieties`                    Variety and duration data

  `crop_cycles`                       Crop planted on a plot and cycle
                                      dates

  `crop_activities`                   General crop activity log

  `irrigation_records`                Irrigation date, amount and method

  `fertilizer_products`               Product nutrient composition

  `fertilizer_records`                Applied product, amount and date

  `disease_records`                   Observation, optional model result
                                      and photo path

  `harvest_records`                   Harvest date, quantity and grade

  `expense_categories`                Expense categories

  `expenses`                          Amount, date, plot/cycle and
                                      receipt path

  `incomes`                           Quantity, unit, price and sale date

  `budgets`                           Budget by plot/crop cycle and
                                      period

  `tasks`                             Reminders and scheduled work

  `conversations`                     Local chatbot conversations

  `chat_messages`                     Local chat messages and model
                                      identifier

  `chat_attachments`                  Private attachment paths

  `knowledge_documents`               Source metadata for agriculture
                                      references

  `knowledge_chunks`                  Searchable local document chunks

  `cached_weather`                    Cached public weather data

  `cached_market_prices`              Cached public market rates

  `app_settings`                      Non-sensitive settings only
  -----------------------------------------------------------------------

Keep images, receipts, models and map packages as private files; store
their paths and metadata in SQLite rather than storing large blobs in
the database.

## 10. Suggested Flutter project layout

``` text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme.dart
  core/
    database/
      app_database.dart
      tables/
      migrations/
    security/
      key_manager.dart
      privacy_policy.dart
    storage/
      private_file_store.dart
    network/
      public_data_client.dart
      allowlist.dart
    localization/
  features/
    dashboard/
    my_plots/
    crops/
    soil/
    weather/
    market/
    finance/
    chatbot/
    disease_detection/
    calendar/
    settings/
  engines/
    gis/
    irrigation/
    fertilizer/
    harvest/
    finance/
    ai/
  shared/
    widgets/
    models/
test/
  unit/
  integration/
  security/
  golden/
assets/
  agriculture_guides/
  crop_catalogue/
  models/
  map_packages/
```

## 11. Implementation roadmap

Version 1 is Phases 1--4 plus the applicable parts of Phase 7.

### Phase 1 --- Secure foundation

-   Create Flutter project and architecture.
-   Add Riverpod and routing.
-   Implement encrypted local database and Keystore-backed key handling.
-   Implement private file storage.
-   Configure backup exclusions and network policy.
-   Set up localization with English as the first language.
-   Add security and migration tests.

### Phase 2 --- My Plots

-   Plot CRUD.
-   Offline map strategy.
-   Polygon drawing/editing and validation.
-   Geodesic area/perimeter calculations.
-   Unit tests for geometry and area conversions.

### Phase 3 --- Crops and soil

-   Crop/variety catalogue.
-   Crop cycles and activity logs.
-   Soil profile with provenance labels.
-   Irrigation and fertilizer record screens.

### Phase 4 --- Finance and calendar

-   Expense/income CRUD.
-   Budget and profitability summaries.
-   Task management and local notifications.
-   Encrypted backup export and restore, covering the database and
    private files.

### Phase 5 --- Agriculture engines and public data

-   Deterministic irrigation, fertilizer and harvest calculations.
-   Public weather and market data cache.
-   Data freshness and source display.
-   Ensure requests use broad region only.

### Phase 6 --- Local AI

-   Benchmark candidate LLMs on target devices.
-   Add local retrieval and typed tool registry.
-   Add AI chat UI with source references.
-   Evaluate Malayalam/English answers if those languages are in product
    scope.
-   Add disease classification only after field validation.

### Phase 7 --- Release hardening

-   Network traffic audit.
-   Offline-mode verification.
-   Backup/restore tests.
-   Performance, memory, battery and thermal tests on 6 GB devices.
-   Accessibility, localization and usability testing.
-   Agronomist review of advice and source material.

## 12. Testing and acceptance criteria

The release is not ready until all applicable criteria pass:

-   App launches and core plot/crop/finance features work with airplane
    mode enabled.
-   No private farm data is transmitted in any network test.
-   Offline-only mode blocks all network activity.
-   Public-data mode sends only documented requests and no private
    records or exact plot coordinates.
-   Database encryption and key recovery behavior are tested on
    supported Android versions.
-   App data is excluded from automatic cloud backup by default.
-   Plot area/perimeter tests include known geometries and unit
    conversions.
-   Financial calculations use integer paise and handle rounding
    correctly.
-   Soil values always show provenance.
-   AI cannot execute arbitrary SQL or silently write records.
-   AI-generated recommendations show assumptions and sources where
    available.
-   Model performance is measured on actual target devices, not inferred
    from parameter count.
-   All third-party packages, model weights, datasets, maps and
    documents have reviewed licenses.

## 13. Development-agent instructions (Claude Code / Codex)

When modifying this repository:

1.  Read this specification before coding.
2.  Preserve the local-only privacy requirement. Do not introduce a
    backend, cloud sync, remote inference, analytics or telemetry.
3.  Before adding a dependency, explain why it is needed and check its
    license, maintenance status, Android support and network behavior.
4.  Prefer small, testable changes and keep business logic out of
    widgets.
5.  Implement calculations as pure Dart functions with unit tests.
6.  Add database migrations for schema changes; never silently discard
    user data.
7.  Add tests for every privacy-sensitive or financial/geospatial
    behavior.
8.  Do not fabricate agricultural data, API credentials, model files or
    public-data sources.
9.  Use mock data in development. Clearly label it as mock data and keep
    it out of production datasets.
10. If a requirement is ambiguous, ask before making a privacy-impacting
    decision.
11. Do not claim a feature is complete unless its tests pass and its
    behavior is verified.
12. Keep a `CHANGELOG.md` or implementation notes updated as major
    features are added.

### First coding task

Start with repository inspection. The Flutter app is already scaffolded in
`krishibot_app/`. Implement only Phase 1: - Flutter app shell; -
Riverpod and GoRouter; - Drift database with a migration test; - secure
key-management abstraction with Android implementation; - private
file-store abstraction; - explicit network policy with offline-only
default; - unit/integration tests.

Do not begin AI, weather, market integrations or GIS features until the
secure foundation is reviewed.

## 14. Open decisions requiring product approval

Do not silently decide these: - Which offline map package and geographic
coverage to ship. - Whether map packages are bundled or
user-downloaded. - Which public weather and market data providers to
support. - Which local LLM and model license to use. - Which Kerala crops
and official agriculture guidance sources are in the first release. -
Whether and when disease detection is included.

## 15. Reference documentation

Check current official documentation during implementation because APIs
and package compatibility change: - Flutter offline-first architecture:
https://docs.flutter.dev/app-architecture/design-patterns/offline-first -
Flutter database selection:
https://docs.flutter.dev/data-and-backend/persistence/choose-a-database -
Flutter SQL architecture:
https://docs.flutter.dev/app-architecture/design-patterns/sql - Flutter
SQLite cookbook: https://docs.flutter.dev/cookbook/persistence/sqlite -
Drift encryption: https://drift.simonbinder.eu/platforms/encryption/ -
Android offline-first architecture:
https://developer.android.com/topic/architecture/data-layer/offline-first
