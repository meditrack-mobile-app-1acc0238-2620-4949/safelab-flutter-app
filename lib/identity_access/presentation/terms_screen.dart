import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../domain/terms.dart';

/// The Terms and Conditions in the language of the app.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key, required this.state, required this.onBack});
  final SafeLabState state;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    final terms = safeLabTerms(spanish: state.spanish);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
          icon: Icon(Icons.arrow_back, color: accentColor(context)),
          tooltip: t('Back', 'Volver'),
        ),
        title: Text(t('Terms and Conditions', 'Términos y condiciones')),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 28),
          children: [
            if (terms.isDraft) ...[
              EmptyState(
                message: t(
                  'Draft under review: this is not the final version.',
                  'Borrador en revisión: no es la versión final.',
                ),
              ),
              const SizedBox(height: 11),
            ],
            Semantics(
              header: true,
              child: Text(
                '${terms.title} — ${t('Version', 'Versión')} ${terms.version} '
                '— ${terms.date}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final (index, section) in terms.sections.indexed) ...[
              const SizedBox(height: 17),
              Semantics(
                header: true,
                child: Text(
                  '${index + 1}. ${section.title}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (final paragraph in section.paragraphs)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(paragraph, style: const TextStyle(height: 1.45)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
