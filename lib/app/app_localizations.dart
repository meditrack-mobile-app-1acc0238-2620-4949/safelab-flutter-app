import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const englishLocale = Locale('en', 'US');

/// Latin American Spanish.
const spanishLocale = Locale('es', '419');

const appLocales = [englishLocale, spanishLocale];

/// Official texts and formats of the Material, Cupertino and Widgets libraries.
/// The texts of the app itself come from `SafeLabState.t`.
const appLocalizationsDelegates = GlobalMaterialLocalizations.delegates;
