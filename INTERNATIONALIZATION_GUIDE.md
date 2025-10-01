# Internationalization Implementation Guide

This document explains how to complete the internationalization of the application after the initial setup.

## Step 1: Generate the Localization Files

Run the following command in the project root to generate the localization files:

```bash
flutter gen-l10n
```

This will generate the necessary files based on the ARB files in `lib/l10n/`.

## Step 2: Update Main File

After generating the localization files, update the `main.dart` file to include the generated delegates:

```dart
localizationsDelegates: const [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
```

## Step 3: Use Translations

To use translations in your files, import the generated localization file and access translations like this:

```dart
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// Inside a widget
Text(AppLocalizations.of(context)!.appTitle),
```

Or using the extension method in `utils/localization_helper.dart`:

```dart
import '../utils/localization_helper.dart';

// Inside a widget
Text(context.l10n.appTitle),
```

## Step 4: Update the Helper

Update the `localization_helper.dart` file to use the generated AppLocalizations:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

extension BuildContextExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
```

## Language Files

The Indonesian translations are in `lib/l10n/app_id.arb` and English translations in `lib/l10n/app_en.arb`.

To add more translations for new text in the app, add entries to these files following the existing format.

## Notes

- The default language is set to Indonesian
- Language selection is available in the Settings page
- Technical terms like "print", "upload", "download", etc. remain in English as requested
