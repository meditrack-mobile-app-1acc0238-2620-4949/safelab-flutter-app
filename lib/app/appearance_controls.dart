import 'package:flutter/material.dart';

import 'app_state.dart';
import 'app_theme.dart';

/// Switches between the light and dark themes.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({
    super.key,
    required this.state,
    required this.onPressed,
  });
  final SafeLabState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: state.darkMode
        ? state.t('Switch to light theme', 'Activar modo claro')
        : state.t('Switch to dark theme', 'Activar modo oscuro'),
    icon: Icon(
      state.darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
    ),
  );
}

/// Switches between English and Spanish, showing the current language.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({
    super.key,
    required this.state,
    required this.onPressed,
  });
  final SafeLabState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    // Written in the language it switches to, for those who need it.
    tooltip: state.t('Cambiar a español', 'Switch to English'),
    icon: ExcludeSemantics(
      child: CircleAvatar(
        radius: 16,
        backgroundColor: SafeLabPalette.indigo,
        child: Text(
          state.spanish ? 'ES' : 'EN',
          // A two-letter badge of fixed size; the tooltip carries its meaning.
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ),
  );
}
