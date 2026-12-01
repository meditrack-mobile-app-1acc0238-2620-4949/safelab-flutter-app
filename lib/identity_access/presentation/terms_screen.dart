import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../domain/terms.dart';

/// The Terms and Conditions, in Spanish, the only language they are written in.
class TermsScreen extends StatelessWidget {
  const TermsScreen({
    super.key,
    required this.state,
    required this.onBack,
    this.terms = safeLabTerms,
  });
  final SafeLabState state;
  final VoidCallback onBack;
  final Terms terms;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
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
            if (!state.spanish) ...[
              const EmptyState(
                message:
                    'The text is shown in Spanish. The English version will be '
                    'written once the draft is approved.',
              ),
              const SizedBox(height: 11),
            ],
            Semantics(
              header: true,
              child: Text(
                'Términos y Condiciones de SafeLab — Versión ${terms.version} '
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
