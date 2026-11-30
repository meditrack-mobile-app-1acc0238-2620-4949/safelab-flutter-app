import 'package:flutter/material.dart';

import '../shared/domain/session_user.dart';
import '../shared/widgets/safelab_widgets.dart';
import 'app_state.dart';
import 'destinations.dart';
import 'sign_out_card.dart';

/// Menu of the sections allowed to the user, profile and sign out.
class MoreScreen extends StatelessWidget {
  const MoreScreen({
    super.key,
    required this.state,
    required this.user,
    required this.onOpenSection,
    required this.onOpenProfile,
    required this.onSignOut,
  });
  final SafeLabState state;
  final SessionUser user;
  final ValueChanged<MoreSection> onOpenSection;
  final VoidCallback onOpenProfile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => ScreenBody(
    children: [
      HeroPanel(title: state.t('More', 'Más'), subtitle: user.organizationName),
      const SizedBox(height: 17),
      for (final section in sectionsFor(user))
        RecordCard(
          title: state.t(section.cardEn, section.cardEs),
          subtitle: state.t(section.descriptionEn, section.descriptionEs),
          onTap: () => onOpenSection(section),
        ),
      RecordCard(
        title: state.t('My profile', 'Mi perfil'),
        onTap: onOpenProfile,
      ),
      SignOutCard(state: state, onSignOut: onSignOut),
    ],
  );
}
