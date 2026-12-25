# CropDoctor Offline

**Offline crop help for Pakistani farmers, in English and Urdu: leaf colour check, symptom checker and a mandi price diary that work with no internet, no account and no data leaving the phone.**

Built for fields where the signal is weak and the nearest agriculture office is a bus ride away. Everything runs on the device: a farmer can check a leaf, work through symptoms, and keep a record of mandi prices without spending a rupee on data.

## What is real in v0.4.0

- **Leaf colour check**: pick a leaf photo (JPG/PNG) and the app measures its colours on-device: healthy green, yellowing, brown/dry and dark-spot ratios, a 0–100 leaf colour score, a plain-language reading (healthy / yellowing stress / brown-spot stress / dark-spot stress / unclear photo) and what to do next, in English and Urdu. Three built-in sample leaves (generated in code, clearly labelled) run through the same analyser so the flow works with no photo.
- **Symptom checker**: choose a crop (wheat, cotton, rice, maize, tomato, potato, sugarcane, onion, mustard, gram), tick what you can see (yellow leaves, brown spots, white powder, wilting, curled leaves, holes/insects, stunted growth, dark patches), and a deterministic rule engine returns the likely issue, a Low/Medium/High severity, and first steps: cultural and organic measures first, with a standing caution about chemicals.
- **New in v0.3.0:** mustard (sarson) and gram (channa, chickpea) joined the symptom checker (ten crops in total) with their own English and Urdu rules: mustard Alternaria blight, white rust and aphid checks, and gram wilt, Ascochyta blight and pod borer checks. Both are winter crops, and both also appear in the mandi price diary. Severity and the standing chemical caution work the same way, and no rule names a chemical brand or dose.
- Sugarcane and onion (added in v0.2.0) keep their own rules: sugarcane red rot, borer and smut checks, and onion purple blotch, basal rot and thrips checks.
- **Mandi price diary**: record prices you saw yourself (crop, market name, Rs. per 40 kg maund, date). Per crop you get the latest price, the change versus your previous entry, and: once you have at least 3 entries: a 7-day trend estimate from a straight-line regression over **your own entries only**. An optional, clearly labelled sample set can be loaded to try it and deleted afterwards.
- **New in v0.4.0: field log.** Record field work you actually did (sowing, watering, fertilizer, spray, weeding, harvest or other work) with the crop, date, what it cost and an optional note. The app shows the total cost recorded, the cost per crop, how many entries you have, and how many days ago you last recorded watering. Entries can be deleted, and everything stays on the device. The log only records what you did; it does not tell you when to water, feed or spray, and it never names a product or dose.
- **History**: every leaf and symptom check is saved on the device with its date, result and score/severity, and can be cleared at any time.
- **English / Urdu**: full Urdu translation with right-to-left layout; the choice is remembered.
- Custom launcher icon (green leaf + medical cross), deep-green and cream theme, readable at phone and laptop widths.

## Honest limits

- **This app does not use AI or any ML model, and it cannot diagnose a disease.** The leaf check counts pixel colours with simple rules; the symptom checker is a rule book. Both give an *indication* to help decide what to check next, and the app says so on screen. Confirm with your local agriculture office before spending money on treatment.
- The app **never prescribes a chemical brand or dose**. If a spray is needed, use a product registered for your crop, follow the label, and confirm locally first.
- Mandi prices are **only what the user types in**. The app never downloads or invents market prices, and the 7-day figure is a trend of your own entries, not a market forecast.
- No account, no server, no analytics: entries and history live in local storage on the device.

## How it works

- `lib/features/leaf/leaf_analyzer.dart`: pure-Dart pixel classification (RGB rules, near-white/transparent background ignored) producing colour ratios, score and category. Photos are decoded with Flutter's own image codec to raw RGBA; no image-processing dependency.
- `lib/features/leaf/sample_leaves.dart`: deterministic synthetic sample leaves fed through the same analyser.
- `lib/features/symptom/symptom_engine.dart`: ordered crop + symptom rules with severity escalation and an honest general-stress fallback.
- `lib/features/mandi/price_predictor.dart`: linear-regression trend over the user's entries; estimate withheld until 3+ entries exist.
- `lib/features/field/field_summary.dart`: plain totals over the user's own field log entries (total cost, cost per crop, days since last recorded watering).
- `lib/data/repository.dart`: SharedPreferences persistence for entries, field log, history and language.
- `lib/core/localization.dart`: every user-facing string in English and Urdu.

## Run it

```bash
flutter pub get
flutter run            # Android or a connected device
flutter run -d chrome  # web
flutter test           # unit + widget tests
flutter build web      # production web build
```

Requires Flutter 3.47 / Dart 3.13 (SDK constraint `^3.13.4`).

## Roadmap (not in v0.4.0)

- A trained on-device disease-recognition model, validated on Pakistani crop photos, clearly separated from the colour indication.
- Urdu voice guidance for low-literacy users.
- Optional live mandi prices from an official source, shown next to: never mixed with: the user's own diary.
- More region-specific symptom rules with agriculture-office review.

## License

MIT © 2026 Malik Ali Raza. See [LICENSE](LICENSE).
