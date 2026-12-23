# KrishiBot

Privacy-first, offline agriculture assistant for Android, built with Flutter.
Read `SPEC.md` before coding. Its privacy requirements are hard constraints.

## Git workflow

- Never push to `main`. Work on a feature branch.
- Always open a pull request when pushing.

## Layout

- `krishibot_app/`: the Flutter app (Android only, application ID `com.krishibot`)
- `SPEC.md`: product and technical specification

There is no backend, and none should be added.

## Commands

Run from `krishibot_app/`:

```bash
flutter pub get
flutter analyze
flutter test
```

## Rules

- Do not add the `INTERNET` permission to the main Android manifest. It belongs
  only in the debug and profile manifests.
- Before adding a dependency, explain why it is needed and check its license,
  maintenance, Android support and network behavior.
- Put calculations in pure Dart functions with unit tests, not in widgets.
- Every database schema change needs a migration and a migration test.
- Do not invent agricultural data or sources. Label mock data as mock.
- Ask before deciding anything listed under "Open decisions" in `SPEC.md`.
