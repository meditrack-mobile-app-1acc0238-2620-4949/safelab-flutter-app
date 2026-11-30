import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

const englishLocale = Locale('en', 'US');

/// Latin American Spanish.
const spanishLocale = Locale('es', '419');

const appLocales = [englishLocale, spanishLocale];

/// Spanish texts of the framework widgets. English comes from Flutter.
///
/// Only the strings this app can show are translated: tooltips, dialog and menu
/// semantics and the text selection menu. Anything else, such as date formats,
/// stays in English, so check this file before adding a new kind of widget.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  _SpanishDelegate<MaterialLocalizations>(_SpanishMaterialLocalizations()),
  _SpanishDelegate<WidgetsLocalizations>(_SpanishWidgetsLocalizations()),
  _SpanishDelegate<CupertinoLocalizations>(_SpanishCupertinoLocalizations()),
];

class _SpanishDelegate<T> extends LocalizationsDelegate<T> {
  const _SpanishDelegate(this._localizations);

  final T _localizations;

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == spanishLocale.languageCode;

  @override
  Future<T> load(Locale locale) => SynchronousFuture<T>(_localizations);

  @override
  bool shouldReload(_SpanishDelegate<T> old) => false;
}

class _SpanishMaterialLocalizations extends DefaultMaterialLocalizations {
  const _SpanishMaterialLocalizations();

  @override
  String get openAppDrawerTooltip => 'Abrir menú de navegación';

  @override
  String get backButtonTooltip => 'Atrás';

  @override
  String get clearButtonTooltip => 'Borrar texto';

  @override
  String get closeButtonTooltip => 'Cerrar';

  @override
  String get deleteButtonTooltip => 'Eliminar';

  @override
  String get moreButtonTooltip => 'Más';

  @override
  String get showMenuTooltip => 'Mostrar menú';

  @override
  String get popupMenuLabel => 'Menú emergente';

  @override
  String get menuDismissLabel => 'Cerrar menú';

  @override
  String get dialogLabel => 'Diálogo';

  @override
  String get alertDialogLabel => 'Alerta';

  @override
  String get searchFieldLabel => 'Buscar';

  @override
  String get scrimLabel => 'Fondo atenuado';

  @override
  String get bottomSheetLabel => 'Hoja inferior';

  @override
  String scrimOnTapHint(String modalRouteContentName) =>
      'Cerrar $modalRouteContentName';

  @override
  String tabLabel({required int tabIndex, required int tabCount}) =>
      'Pestaña $tabIndex de $tabCount';

  @override
  String get cancelButtonLabel => 'Cancelar';

  @override
  String get closeButtonLabel => 'Cerrar';

  @override
  String get continueButtonLabel => 'Continuar';

  @override
  String get okButtonLabel => 'Aceptar';

  @override
  String get saveButtonLabel => 'Guardar';

  @override
  String get copyButtonLabel => 'Copiar';

  @override
  String get cutButtonLabel => 'Cortar';

  @override
  String get pasteButtonLabel => 'Pegar';

  @override
  String get selectAllButtonLabel => 'Seleccionar todo';

  @override
  String get lookUpButtonLabel => 'Consultar';

  @override
  String get searchWebButtonLabel => 'Buscar en la web';

  @override
  String get shareButtonLabel => 'Compartir';

  @override
  String get scanTextButtonLabel => 'Escanear texto';

  @override
  String get modalBarrierDismissLabel => 'Cerrar';

  @override
  String get refreshIndicatorSemanticLabel => 'Actualizar';

  @override
  String remainingTextFieldCharacterCount(int remaining) => switch (remaining) {
    0 => 'No quedan caracteres',
    1 => 'Queda 1 carácter',
    _ => 'Quedan $remaining caracteres',
  };
}

class _SpanishWidgetsLocalizations extends DefaultWidgetsLocalizations {
  const _SpanishWidgetsLocalizations();

  @override
  String get copyButtonLabel => 'Copiar';

  @override
  String get cutButtonLabel => 'Cortar';

  @override
  String get pasteButtonLabel => 'Pegar';

  @override
  String get selectAllButtonLabel => 'Seleccionar todo';

  @override
  String get lookUpButtonLabel => 'Consultar';

  @override
  String get searchWebButtonLabel => 'Buscar en la web';

  @override
  String get shareButtonLabel => 'Compartir';

  @override
  String get searchResultsFound => 'Se encontraron resultados';

  @override
  String get noResultsFound => 'No se encontraron resultados';

  @override
  String get radioButtonUnselectedLabel => 'No seleccionado';
}

/// `MaterialApp` also requires Cupertino texts for every supported locale.
class _SpanishCupertinoLocalizations extends DefaultCupertinoLocalizations {
  const _SpanishCupertinoLocalizations();

  @override
  String get copyButtonLabel => 'Copiar';

  @override
  String get cutButtonLabel => 'Cortar';

  @override
  String get pasteButtonLabel => 'Pegar';

  @override
  String get selectAllButtonLabel => 'Seleccionar todo';

  @override
  String get lookUpButtonLabel => 'Consultar';

  @override
  String get searchWebButtonLabel => 'Buscar en la web';

  @override
  String get shareButtonLabel => 'Compartir...';

  @override
  String get modalBarrierDismissLabel => 'Cerrar';
}
