# kunalmanocha.com

Source of my portfolio site, a Flutter web app. The text lives in Cloud
Firestore; the site and the CV (`web/Kunal-Manocha-CV.pdf`) are served by
Firebase Hosting.

## Run

```bash
flutter pub get
flutter run -d chrome
```

## Structure

```
lib/
  main.dart            Firebase start-up, then runApp
  app.dart             wires repositories into cubits and builds MaterialApp
  core/
    data/              ContentRepository, its Firestore version, JSON readers
    state/             ContentCubit and ContentState (loading, loaded, failed)
    theme/             colours, seeds, type, ThemeData
    layout/            breakpoints and fluid sizes
    navigation/        scrolling to a section
    inspect/           Inspect mode labels
    services/          links, CV download, email, clipboard
    widgets/           buttons, cards, section header, grid
  modules/<section>/   model, bloc and ui of each section
test/
tool/seed/             the Firestore content and the script that writes it
```

Each section reads one Firestore document. Its model parses the JSON, a
`ContentCubit` subclass loads it through a `ContentRepository`, and the
section widget shows it through `ContentBuilder`, which also handles the
failed state with a Retry. `HomeBloc` drives the start-up loader: it waits
for every section and the web fonts, and offers Retry for a section that
failed.

Visitor-facing state that two sections share lives in its own small cubit:
the open project, the open roles, the device demo and the playground. Theme
mode and seed colour live in `ThemeBloc`.

## Content

`tool/seed/content.json` holds the text of every section, keyed by Firestore
path (`Collection/document`). To change the site's text, edit that file and
run:

```bash
node tool/seed/seed_firestore.mjs
```

This saves the current documents to `tool/seed/backup-<time>.json` and prints
what would change. Add `--write` to replace the documents. It uses the
Firebase CLI login on the machine (`firebase login`). The tests parse
`content.json`, so a field the models can't read fails `flutter test`.

## Test

```bash
flutter analyze
flutter test
```

The tests cover the models against the seed content, the cubits, and the
whole page at 390, 834 and 1440 px wide, failing on any layout overflow,
including every device tab and playground setting.

## Deploy

```bash
flutter build web --wasm
firebase deploy --only hosting
```

`--wasm` builds the page twice: WebAssembly with the skwasm renderer for
Chrome and Edge, which scrolls without dropped frames, and JavaScript with
CanvasKit for other browsers, which the loader picks automatically.
